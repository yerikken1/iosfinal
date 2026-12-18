import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/formatters.dart';
import '../models/bank_card.dart';
import '../models/default_categories.dart';
import '../models/entry_kind.dart';
import '../models/expense.dart';
import '../models/expense_category.dart';
import '../services/local_store.dart';

/// The single source of truth for cards, categories, expenses and income.
///
/// Every change is saved to the device and announced to all listeners, so
/// card screens, the expense list and the statistics always agree.
///
/// Lists are never changed in place: every change builds a new list and
/// assigns it. Code that still holds the old list keeps a consistent
/// snapshot, and comparing old and new state by reference stays reliable.
class FinanceProvider extends ChangeNotifier {
  FinanceProvider(this._store) {
    _cards = List.of(_store.loadCards());
    _expenses = List.of(_store.loadExpenses())..sort(_newestFirst);

    final saved = _store.loadCategories();
    _categories = List.of(
      saved?.map(DefaultCategories.withCurrentColor) ??
          DefaultCategories.create(),
    );
    // Data saved before income existed has no income categories yet.
    final needsIncome = !_categories.any((c) => c.kind == EntryKind.income);
    if (needsIncome) {
      _categories.addAll(DefaultCategories.createIncome());
    }
    if (saved == null || needsIncome) {
      unawaited(_store.saveCategories(_categories));
    }
  }

  /// Later dates first; on the same date the one created last comes first.
  static int _newestFirst(Expense a, Expense b) {
    final byDate = b.date.compareTo(a.date);
    return byDate != 0 ? byDate : b.id.compareTo(a.id);
  }

  final LocalStore _store;
  late List<BankCard> _cards;
  late List<ExpenseCategory> _categories;
  late List<Expense> _expenses;

  List<BankCard> get cards => List.unmodifiable(_cards);

  /// The expense categories.
  List<ExpenseCategory> get categories => categoriesOf(EntryKind.expense);

  List<ExpenseCategory> get incomeCategories => categoriesOf(EntryKind.income);

  List<ExpenseCategory> categoriesOf(EntryKind kind) =>
      List.unmodifiable(_categories.where((c) => c.kind == kind));

  /// Every expense and income of every card, newest first.
  List<Expense> get entries => List.unmodifiable(_expenses);

  /// Every expense of every card, newest first.
  List<Expense> get expenses => _entriesOf(EntryKind.expense);

  /// Every income of every card, newest first.
  List<Expense> get incomes => _entriesOf(EntryKind.income);

  List<Expense> _entriesOf(EntryKind kind) =>
      List.unmodifiable(_expenses.where((e) => e.kind == kind));

  /// The currency a record's amount is in; null when its card is gone.
  String? currencyOf(Expense entry) {
    final card = cardById(entry.cardId);
    return card == null ? null : entry.currency ?? card.currency;
  }

  BankCard? cardById(String id) {
    for (final card in _cards) {
      if (card.id == id) {
        return card;
      }
    }
    return null;
  }

  ExpenseCategory? categoryById(String id) {
    for (final category in _categories) {
      if (category.id == id) {
        return category;
      }
    }
    return null;
  }

  List<Expense> entriesForCard(String cardId) =>
      _expenses.where((e) => e.cardId == cardId).toList();

  List<Expense> expensesForCard(String cardId) =>
      entriesForCard(cardId).where((e) => e.kind == EntryKind.expense).toList();

  bool isCategoryInUse(String categoryId) =>
      _expenses.any((e) => e.categoryId == categoryId);

  /// Sums [expenses] per currency, using the currency of each record.
  Map<String, double> totalsByCurrency(Iterable<Expense> expenses) {
    final entered = <String, List<double>>{};
    for (final expense in expenses) {
      final currency = currencyOf(expense);
      if (currency != null) {
        entered.putIfAbsent(currency, () => []).add(expense.amount);
      }
    }
    return {
      for (final entry in entered.entries) entry.key: sumMoney(entry.value),
    };
  }

  BankCard addCard({
    required String cardName,
    required String bankName,
    required int colorValue,
    required String currency,
  }) {
    final card = BankCard(
      id: generateId(),
      cardName: cardName,
      bankName: bankName,
      colorValue: colorValue,
      currency: currency,
      createdAt: DateTime.now(),
    );
    _cards = [..._cards, card];
    _saveCards();
    return card;
  }

  /// Whether the currency of the card can be changed: only while it has no
  /// records, because older ones take their currency from the card.
  bool canChangeCurrency(String cardId) => entriesForCard(cardId).isEmpty;

  /// Saves [card]; returns false and changes nothing when the card is unknown
  /// or its currency would change although it already has expenses.
  bool updateCard(BankCard card) {
    final current = cardById(card.id);
    if (current == null) {
      return false;
    }
    if (current.currency != card.currency && !canChangeCurrency(card.id)) {
      return false;
    }
    _cards = [for (final c in _cards) c.id == card.id ? card : c];
    _saveCards();
    return true;
  }

  /// The records of [cardId] that are in the card's own currency; only these
  /// are converted when they move to a card of another currency.
  List<Expense> entriesInCardCurrency(String cardId) {
    final currency = cardById(cardId)?.currency;
    return entriesForCard(cardId)
        .where((e) => currencyOf(e) == currency)
        .toList();
  }

  /// Whether moving the records of [cardId] at [rate] keeps every converted
  /// amount above zero and within [AppConstants.maxAmount].
  bool isConversionValid(String cardId, double rate) {
    return entriesInCardCurrency(cardId).every((expense) {
      final converted = convertAmount(expense.amount, rate);
      return converted > 0 && converted <= AppConstants.maxAmount;
    });
  }

  /// Deletes a card; its records are moved to [moveToCardId], or deleted
  /// with it when that is null.
  ///
  /// When the target card has another currency, the amounts in this card's
  /// currency are converted with [rate] (units of the target currency per unit
  /// of this card's currency); amounts in other currencies stay as they are.
  /// Throws [ArgumentError], changing nothing, when the target
  /// does not exist, when a rate is needed and missing or unusable, or when
  /// the rate would make an amount zero or too large.
  void deleteCard(String cardId, {String? moveToCardId, double? rate}) {
    final source = cardById(cardId);
    final target = moveToCardId == null ? null : cardById(moveToCardId);
    if (moveToCardId != null && target == null) {
      throw ArgumentError.value(moveToCardId, 'moveToCardId', 'unknown card');
    }
    final converted =
        source != null && target != null && source.currency != target.currency
        ? {for (final e in entriesInCardCurrency(cardId)) e.id}
        : const <String>{};
    final converts = converted.isNotEmpty;
    if (converts) {
      if (rate == null || rate <= 0 || !isConversionValid(cardId, rate)) {
        throw ArgumentError.value(rate, 'rate', 'needed to change currency');
      }
    }

    _cards = _cards.where((c) => c.id != cardId).toList();
    if (moveToCardId == null) {
      _expenses = _expenses.where((e) => e.cardId != cardId).toList();
    } else {
      _expenses = [
        for (final e in _expenses)
          if (e.cardId != cardId)
            e
          else if (converted.contains(e.id))
            e.copyWith(
              cardId: moveToCardId,
              amount: convertAmount(e.amount, rate!),
              currency: target!.currency,
            )
          else
            // Written down, so the new card does not change it.
            e.copyWith(
              cardId: moveToCardId,
              currency: e.currency ?? source!.currency,
            ),
      ];
    }
    unawaited(_store.saveExpenses(_expenses));
    _saveCards();
  }

  ExpenseCategory addCategory({
    required String name,
    required int colorValue,
    required String iconKey,
    EntryKind kind = EntryKind.expense,
  }) {
    final category = ExpenseCategory(
      id: generateId(),
      name: name,
      colorValue: colorValue,
      iconKey: iconKey,
      createdAt: DateTime.now(),
      kind: kind,
    );
    _categories = [..._categories, category];
    unawaited(_store.saveCategories(_categories));
    notifyListeners();
    return category;
  }

  /// Deletes an unused category; returns false when expenses still use it.
  bool deleteCategory(String categoryId) {
    if (isCategoryInUse(categoryId)) {
      return false;
    }
    _categories = _categories.where((c) => c.id != categoryId).toList();
    unawaited(_store.saveCategories(_categories));
    notifyListeners();
    return true;
  }

  Expense addExpense({
    required String cardId,
    required String categoryId,
    required double amount,
    required String description,
    required DateTime date,
    required String notes,
    EntryKind kind = EntryKind.expense,
    String? currency,
  }) {
    final expense = Expense(
      id: generateId(),
      cardId: cardId,
      categoryId: categoryId,
      amount: amount,
      description: description,
      date: date,
      notes: notes,
      kind: kind,
      currency: currency,
    );
    _expenses = [..._expenses, expense];
    _saveExpenses();
    return expense;
  }

  void updateExpense(Expense expense) {
    if (!_expenses.any((e) => e.id == expense.id)) {
      return;
    }
    _expenses = [for (final e in _expenses) e.id == expense.id ? expense : e];
    _saveExpenses();
  }

  void deleteExpense(String expenseId) {
    _expenses = _expenses.where((e) => e.id != expenseId).toList();
    _saveExpenses();
  }

  void _saveCards() {
    unawaited(_store.saveCards(_cards));
    notifyListeners();
  }

  void _saveExpenses() {
    _expenses = [..._expenses]..sort(_newestFirst);
    unawaited(_store.saveExpenses(_expenses));
    notifyListeners();
  }
}
