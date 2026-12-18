import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_language.dart';
import '../models/bank_card.dart';
import '../models/expense.dart';
import '../models/expense_category.dart';

/// Reads and writes everything the app keeps on the device, as JSON strings.
///
/// Only entered data and the user's chosen filters are stored; chart totals
/// are always recalculated from the expenses.
class LocalStore {
  const LocalStore(this._prefs);

  final SharedPreferences _prefs;

  static const String _cardsKey = 'cards';
  static const String _categoriesKey = 'categories';
  static const String _expensesKey = 'expenses';
  static const String _themeKey = 'theme_mode';
  static const String _languageKey = 'language';
  static const String _cardFilterKey = 'stats_card_filter';
  static const String _hiddenCategoriesKey = 'stats_hidden_categories';
  static const String _currencyKey = 'stats_currency';
  static const String _ratesKey = 'rates_cache';

  List<BankCard> loadCards() =>
      _readList(_cardsKey, BankCard.fromJson) ?? const [];

  /// Null when categories were never saved, i.e. on the first launch.
  List<ExpenseCategory>? loadCategories() =>
      _readList(_categoriesKey, ExpenseCategory.fromJson);

  List<Expense> loadExpenses() =>
      _readList(_expensesKey, Expense.fromJson) ?? const [];

  Future<void> saveCards(List<BankCard> cards) =>
      _writeList(_cardsKey, cards.map((c) => c.toJson()));

  Future<void> saveCategories(List<ExpenseCategory> categories) =>
      _writeList(_categoriesKey, categories.map((c) => c.toJson()));

  Future<void> saveExpenses(List<Expense> expenses) =>
      _writeList(_expensesKey, expenses.map((e) => e.toJson()));

  ThemeMode loadThemeMode() {
    final name = _prefs.getString(_themeKey);
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == name,
      orElse: () => ThemeMode.system,
    );
  }

  Future<void> saveThemeMode(ThemeMode mode) =>
      _prefs.setString(_themeKey, mode.name);

  AppLanguage loadLanguage() {
    final name = _prefs.getString(_languageKey);
    return AppLanguage.values.firstWhere(
      (language) => language.name == name,
      orElse: () => AppLanguage.kk,
    );
  }

  Future<void> saveLanguage(AppLanguage language) =>
      _prefs.setString(_languageKey, language.name);

  /// The card the statistics are filtered by; null means all cards.
  String? loadCardFilter() => _prefs.getString(_cardFilterKey);

  Future<void> saveCardFilter(String? cardId) =>
      _writeString(_cardFilterKey, cardId);

  /// Categories the user switched off in the chart.
  ///
  /// Hidden ids are stored rather than selected ones, so a category created
  /// later is shown by default.
  Set<String> loadHiddenCategoryIds() =>
      (_prefs.getStringList(_hiddenCategoriesKey) ?? const []).toSet();

  Future<void> saveHiddenCategoryIds(Set<String> ids) =>
      _prefs.setStringList(_hiddenCategoriesKey, ids.toList());

  String? loadStatsCurrency() => _prefs.getString(_currencyKey);

  Future<void> saveStatsCurrency(String currency) =>
      _prefs.setString(_currencyKey, currency);

  /// The last downloaded rates (tenge per unit) and when they arrived; null
  /// when none were saved or the saved text cannot be read.
  ({Map<String, double> tengePerUnit, DateTime date})? loadRates() {
    final raw = _prefs.getString(_ratesKey);
    if (raw == null) {
      return null;
    }
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return (
        tengePerUnit: {
          for (final entry in (json['rates'] as Map<String, dynamic>).entries)
            entry.key: (entry.value as num).toDouble(),
        },
        date: DateTime.parse(json['date'] as String),
      );
    } on Object {
      return null;
    }
  }

  Future<void> saveRates(Map<String, double> tengePerUnit, DateTime date) =>
      _prefs.setString(
        _ratesKey,
        jsonEncode({'date': date.toIso8601String(), 'rates': tengePerUnit}),
      );

  /// Decodes a saved list item by item, so one malformed entry is skipped
  /// instead of losing the whole list.
  ///
  /// Null when nothing was saved, when the text is not a JSON list, or when
  /// it holds items but none of them can be read.
  List<T>? _readList<T>(String key, T Function(Map<String, dynamic>) fromJson) {
    final raw = _prefs.getString(key);
    if (raw == null) {
      return null;
    }
    final List<dynamic> decoded;
    try {
      decoded = jsonDecode(raw) as List<dynamic>;
    } on Object {
      return null;
    }
    final items = <T>[];
    for (final item in decoded) {
      try {
        items.add(fromJson(item as Map<String, dynamic>));
      } on Object {
        continue;
      }
    }
    return decoded.isNotEmpty && items.isEmpty ? null : items;
  }

  Future<void> _writeList(String key, Iterable<Map<String, dynamic>> items) {
    return _prefs.setString(key, jsonEncode(items.toList()));
  }

  Future<void> _writeString(String key, String? value) {
    return value == null ? _prefs.remove(key) : _prefs.setString(key, value);
  }
}
