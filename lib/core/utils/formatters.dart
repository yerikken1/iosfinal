import 'dart:math';

import '../constants/app_constants.dart';
import '../constants/currencies.dart';

const List<String> _monthNames = [
  'қаңтар',
  'ақпан',
  'наурыз',
  'сәуір',
  'мамыр',
  'маусым',
  'шілде',
  'тамыз',
  'қыркүйек',
  'қазан',
  'қараша',
  'желтоқсан',
];

/// Non-breaking space, so an amount never wraps in the middle.
const String _space = ' ';

/// Formats [amount] the Kazakh way, e.g. `1 234,50 ₸`.
///
/// Thousands are separated by spaces, the decimal mark is a comma, the
/// currency symbol follows the number, and whole amounts show no fraction.
String formatMoney(
  double amount, {
  String currency = AppConstants.defaultCurrency,
}) {
  final parts = amount.abs().toStringAsFixed(2).split('.');
  final digits = parts.first;

  final grouped = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      grouped.write(_space);
    }
    grouped.write(digits[i]);
  }

  final sign = amount < 0 ? '-' : '';
  final fraction = parts.last == '00' ? '' : ',${parts.last}';
  return '$sign$grouped$fraction$_space${Currency.symbolOf(currency)}';
}

/// Formats several per-currency totals as one line, e.g. `5 000 ₸ · 40 $`.
String formatTotals(Map<String, double> totals) {
  if (totals.isEmpty) {
    return formatMoney(0);
  }
  return totals.entries
      .map((entry) => formatMoney(entry.value, currency: entry.key))
      .join(' · ');
}

/// Formats [percent] with a decimal comma, e.g. `33,3%`; whole values drop it.
String formatPercent(double percent) {
  final text = percent.toStringAsFixed(1);
  final trimmed = text.endsWith('.0')
      ? text.substring(0, text.length - 2)
      : text;
  return '${trimmed.replaceAll('.', ',')}%';
}

/// Formats [date] as a readable Kazakh date, e.g. `9 қазан 2026`.
String formatDate(DateTime date) {
  return '${date.day} ${_monthNames[date.month - 1]} ${date.year}';
}

/// Formats the month of [date] with its year, e.g. `Қазан 2026`.
String formatMonthYear(DateTime date) {
  final name = _monthNames[date.month - 1];
  final capital = name[0].toUpperCase() + name.substring(1);
  return '$capital ${date.year}';
}

/// A three-letter month label for chart axes, e.g. `қаз`.
String formatMonthShort(DateTime date) {
  return _monthNames[date.month - 1].substring(0, 3);
}

/// Parses a typed amount, accepting a comma or a dot and ignoring spaces.
///
/// Returns null when [input] is not a number.
double? parseAmount(String input) {
  final cleaned = input.replaceAll(RegExp(r'\s'), '').replaceAll(',', '.');
  return double.tryParse(cleaned);
}

final Random _random = Random();

/// Upper bound for the random part of an id.
///
/// A literal, not `1 << 32`: on the web bit shifts are 32-bit, so that
/// expression is 0 there and `nextInt` throws, which stopped cards from
/// being added at all.
const int _randomRange = 4294967296;

/// A unique id for a new card, category or expense.
String generateId() {
  final time = DateTime.now().microsecondsSinceEpoch;
  return '$time-${_random.nextInt(_randomRange)}';
}
