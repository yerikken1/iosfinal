import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/formatters.dart';
import '../models/bank_card.dart';
import '../models/default_categories.dart';
import '../models/expense.dart';
import '../models/expense_category.dart';
import '../services/local_store.dart';

/// The single source of truth for cards, categories and expenses.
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
    if (saved == null) {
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
  List<ExpenseCategory> get categories => List.unmodifiable(_categories);

  /// Every expense of every card, newest first.
  List<Expense> get expenses => List.unmodifiable(_expenses);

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

  List<Expense> expensesForCard(String cardId) =>
      _expenses.where((e) => e.cardId == cardId).toList();

  bool isCategoryInUse(String categoryId) =>
      _expenses.any((e) => e.categoryId == categoryId);

  /// Sums [expenses] per currency, using the currency of each expense's card.
  Map<String, double> totalsByCurrency(Iterable<Expense> expenses) {
    final entered = <String, List<double>>{};
    for (final expense in expenses) {
      final currency = cardById(expense.cardId)?.currency;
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
  /// expenses, because amounts are never converted behind the user's back.
  bool canChangeCurrency(String cardId) => expensesForCard(cardId).isEmpty;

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

  /// Whether moving the expenses of [cardId] at [rate] keeps every converted
  /// amount above zero and within [AppConstants.maxAmount].
  bool isConversionValid(String cardId, double rate) {
    return expensesForCard(cardId).every((expense) {
      final converted = convertAmount(expense.amount, rate);
      return converted > 0 && converted <= AppConstants.maxAmount;
    });
  }

  /// Deletes a card; its expenses are moved to [moveToCardId], or deleted
  /// with it when that is null.
  ///
  /// When the target card has another currency the amounts are converted
  /// with [rate] (units of the target currency per unit of this card's
  /// currency). Throws [ArgumentError], changing nothing, when the target
  /// does not exist, when a rate is needed and missing or unusable, or when
  /// the rate would make an amount zero or too large.
  void deleteCard(String cardId, {String? moveToCardId, double? rate}) {
    final source = cardById(cardId);
    final target = moveToCardId == null ? null : cardById(moveToCardId);
    if (moveToCardId != null && target == null) {
      throw ArgumentError.value(moveToCardId, 'moveToCardId', 'unknown card');
    }
    final converts =
        source != null && target != null && source.currency != target.currency;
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
          else if (converts)
            e.copyWith(
              cardId: moveToCardId,
              amount: convertAmount(e.amount, rate!),
            )
          else
            e.copyWith(cardId: moveToCardId),
      ];
    }
    unawaited(_store.saveExpenses(_expenses));
    _saveCards();
  }

  ExpenseCategory addCategory({
    required String name,
    required int colorValue,
    required String iconKey,
  }) {
    final category = ExpenseCategory(
      id: generateId(),
      name: name,
      colorValue: colorValue,
      iconKey: iconKey,
      createdAt: DateTime.now(),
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
  }) {
    final expense = Expense(
      id: generateId(),
      cardId: cardId,
      categoryId: categoryId,
      amount: amount,
      description: description,
      date: date,
      notes: notes,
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
