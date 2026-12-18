import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/currencies.dart';
import '../models/entry_kind.dart';
import '../models/expense.dart';
import '../services/analytics_service.dart';
import '../services/currency_converter.dart';
import '../services/local_store.dart';
import 'finance_provider.dart';

/// The statistics screen's choices: expenses or income, month, card filter,
/// currency and chart categories.
///
/// It holds only the selection. The numbers come from [AnalyticsService]
/// every time, so they follow the expenses in [FinanceProvider] by themselves.
class StatsController extends ChangeNotifier {
  StatsController(this._store, {DateTime? now})
    : _now = now ?? DateTime.now(),
      _cardFilter = _store.loadCardFilter(),
      _hiddenCategoryIds = _store.loadHiddenCategoryIds(),
      _currency = _store.loadStatsCurrency() {
    _month = DateTime(_now.year, _now.month);
  }

  final LocalStore _store;
  final DateTime _now;
  late DateTime _month;
  String? _cardFilter;
  Set<String> _hiddenCategoryIds;
  String? _currency;
  EntryKind _kind = EntryKind.expense;

  /// Whether the spending or the income is shown.
  EntryKind get kind => _kind;

  void selectKind(EntryKind kind) {
    _kind = kind;
    notifyListeners();
  }

  /// The first day of the month being shown.
  DateTime get month => _month;

  Set<String> get hiddenCategoryIds => Set.unmodifiable(_hiddenCategoryIds);

  bool get canGoForward => _month.isBefore(DateTime(_now.year, _now.month));

  void previousMonth() => _setMonth(DateTime(_month.year, _month.month - 1));

  void nextMonth() {
    if (canGoForward) {
      _setMonth(DateTime(_month.year, _month.month + 1));
    }
  }

  void _setMonth(DateTime month) {
    _month = month;
    notifyListeners();
  }

  /// The card the statistics are limited to; null if all cards or if the
  /// saved card no longer exists.
  String? cardFilter(FinanceProvider finance) {
    final id = _cardFilter;
    return id != null && finance.cardById(id) != null ? id : null;
  }

  void selectCard(String? cardId) {
    _cardFilter = cardId;
    unawaited(_store.saveCardFilter(cardId));
    notifyListeners();
  }

  /// The currency shared by every card in view; null when they differ.
  String? _cardsCurrency(FinanceProvider finance) {
    final ids = scopeCardIds(finance);
    final codes = {
      for (final card in finance.cards)
        if (ids.contains(card.id)) card.currency,
    };
    return codes.length == 1 ? codes.single : null;
  }

  /// The currencies the numbers can be shown in.
  List<String> currencies(FinanceProvider finance) =>
      Currency.withAccountCodes(_cardsCurrency(finance));

  /// The currency the numbers on screen are in: the chosen one, or else the
  /// cards' own, or else tenge.
  String currency(FinanceProvider finance) {
    final chosen = _currency;
    if (chosen != null && currencies(finance).contains(chosen)) {
      return chosen;
    }
    return _cardsCurrency(finance) ?? AppConstants.defaultCurrency;
  }

  void selectCurrency(String currency) {
    _currency = currency;
    unawaited(_store.saveStatsCurrency(currency));
    notifyListeners();
  }

  /// The ids of the cards whose records are counted right now.
  Set<String> scopeCardIds(FinanceProvider finance) {
    final filterId = cardFilter(finance);
    if (filterId != null) {
      return {filterId};
    }
    return {for (final card in finance.cards) card.id};
  }

  bool isCategorySelected(String categoryId) =>
      !_hiddenCategoryIds.contains(categoryId);

  void toggleCategory(String categoryId) {
    final next = Set.of(_hiddenCategoryIds);
    if (!next.remove(categoryId)) {
      next.add(categoryId);
    }
    _setHidden(next);
  }

  void selectAllCategories() => _setHidden({});

  /// Switches off the given categories; the other side's choice stays.
  void clearCategories(Iterable<String> allCategoryIds) =>
      _setHidden({..._hiddenCategoryIds, ...allCategoryIds});

  void _setHidden(Set<String> ids) {
    _hiddenCategoryIds = ids;
    unawaited(_store.saveHiddenCategoryIds(ids));
    notifyListeners();
  }

  /// The expenses or income of the cards in view, converted to [currency];
  /// null while a needed rate is unknown.
  List<Expense>? records(
    FinanceProvider finance,
    CurrencyConverter converter,
  ) {
    final ids = scopeCardIds(finance);
    final all = _kind == EntryKind.income ? finance.incomes : finance.expenses;
    return converter.convertAll(
      all.where((record) => ids.contains(record.cardId)),
      currency(finance),
      finance.currencyOf,
    );
  }

  /// The month's [records] by category for the current card filter.
  AnalyticsSummary summary(
    FinanceProvider finance, {
    CurrencyConverter converter = const CurrencyConverter({}),
  }) {
    return AnalyticsService.summarize(
      expenses: records(finance, converter) ?? const [],
      categories: finance.categoriesOf(_kind),
      month: _month,
      hiddenCategoryIds: _hiddenCategoryIds,
    );
  }
}
