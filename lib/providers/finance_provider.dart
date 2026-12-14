import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/formatters.dart';
import '../data/models/bank_card.dart';
import '../data/models/default_categories.dart';
import '../data/models/expense.dart';
import '../data/models/expense_category.dart';
import '../data/storage/local_store.dart';

/// The single source of truth for cards, categories and expenses.
///
/// Every change is saved to the device and announced to all listeners, so
/// card screens, the expense list and the statistics always agree.
class FinanceProvider extends ChangeNotifier {
  FinanceProvider(this._store) {
    _cards = List.of(_store.loadCards());
    _expenses = List.of(_store.loadExpenses())..sort(_newestFirst);

    final saved = _store.loadCategories();
    _categories = List.of(saved ?? DefaultCategories.create());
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
    _cards.add(card);
    _saveCards();
    return card;
  }

  /// Whether the currency of the card can be changed: only while it has no
  /// expenses, because amounts are never converted behind the user's back.
  bool canChangeCurrency(String cardId) => expensesForCard(cardId).isEmpty;

  /// Saves [card]; returns false and changes nothing when the card is unknown
  /// or its currency would change although it already has expenses.
  bool updateCard(BankCard card) {
    final index = _cards.indexWhere((c) => c.id == card.id);
    if (index == -1) {
      return false;
    }
    if (_cards[index].currency != card.currency &&
        !canChangeCurrency(card.id)) {
      return false;
    }
    _cards[index] = card;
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

    _cards.removeWhere((c) => c.id == cardId);
    if (moveToCardId == null) {
      _expenses.removeWhere((e) => e.cardId == cardId);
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
    _categories.add(category);
    unawaited(_store.saveCategories(_categories));
    notifyListeners();
    return category;
  }

  /// Deletes an unused category; returns false when expenses still use it.
  bool deleteCategory(String categoryId) {
    if (isCategoryInUse(categoryId)) {
      return false;
    }
    _categories.removeWhere((c) => c.id == categoryId);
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
    _expenses.add(expense);
    _saveExpenses();
    return expense;
  }

  void updateExpense(Expense expense) {
    final index = _expenses.indexWhere((e) => e.id == expense.id);
    if (index == -1) {
      return;
    }
    _expenses[index] = expense;
    _saveExpenses();
  }

  void deleteExpense(String expenseId) {
    _expenses.removeWhere((e) => e.id == expenseId);
    _saveExpenses();
  }

  void _saveCards() {
    unawaited(_store.saveCards(_cards));
    notifyListeners();
  }

  void _saveExpenses() {
    _expenses.sort(_newestFirst);
    unawaited(_store.saveExpenses(_expenses));
    notifyListeners();
  }
}
