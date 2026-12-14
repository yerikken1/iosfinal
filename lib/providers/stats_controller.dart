import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../data/storage/local_store.dart';
import '../services/analytics_service.dart';
import 'finance_provider.dart';

/// The statistics screen's choices: month, card filter and chart categories.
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

  /// Currencies of the cards that "All cards" would combine.
  List<String> currencies(FinanceProvider finance) {
    final codes = <String>[];
    for (final card in finance.cards) {
      if (!codes.contains(card.currency)) {
        codes.add(card.currency);
      }
    }
    return codes;
  }

  /// Whether the user must pick one currency, since amounts are never
  /// converted or added across currencies.
  bool needsCurrencyChoice(FinanceProvider finance) =>
      cardFilter(finance) == null && currencies(finance).length > 1;

  /// The currency the numbers on screen are in.
  String currency(FinanceProvider finance) {
    final filterId = cardFilter(finance);
    if (filterId != null) {
      return finance.cardById(filterId)!.currency;
    }
    final codes = currencies(finance);
    if (codes.isEmpty) {
      return AppConstants.defaultCurrency;
    }
    if (_currency != null && codes.contains(_currency)) {
      return _currency!;
    }
    return codes.contains(AppConstants.defaultCurrency)
        ? AppConstants.defaultCurrency
        : codes.first;
  }

  void selectCurrency(String currency) {
    _currency = currency;
    unawaited(_store.saveStatsCurrency(currency));
    notifyListeners();
  }

  /// The ids of the cards whose expenses are counted right now.
  Set<String> scopeCardIds(FinanceProvider finance) {
    final filterId = cardFilter(finance);
    if (filterId != null) {
      return {filterId};
    }
    final code = currency(finance);
    return {
      for (final card in finance.cards)
        if (card.currency == code) card.id,
    };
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

  void clearCategories(Iterable<String> allCategoryIds) =>
      _setHidden(allCategoryIds.toSet());

  void _setHidden(Set<String> ids) {
    _hiddenCategoryIds = ids;
    unawaited(_store.saveHiddenCategoryIds(ids));
    notifyListeners();
  }

  /// The month's spending by category for the current card filter.
  AnalyticsSummary summary(FinanceProvider finance) {
    return AnalyticsService.summarize(
      expenses: finance.expenses,
      categories: finance.categories,
      month: _month,
      cardIds: scopeCardIds(finance),
      hiddenCategoryIds: _hiddenCategoryIds,
    );
  }
}
