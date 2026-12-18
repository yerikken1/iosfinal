import 'dart:math';

import '../constants/app_constants.dart';
import '../constants/app_strings.dart';
import '../constants/currencies.dart';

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

  final isZero = parts.first == '0' && parts.last == '00';
  final sign = amount < 0 && !isZero ? '-' : '';
  final fraction = parts.last == '00' ? '' : ',${parts.last}';
  return '$sign$grouped$fraction$_space${Currency.symbolOf(currency)}';
}

/// Formats a positive [amount] with its direction: `+500 ₸` for income,
/// `-500 ₸` for spending; zero has no sign.
String formatSigned(
  double amount, {
  required bool income,
  String currency = AppConstants.defaultCurrency,
}) {
  if (!income) {
    return formatMoney(-amount, currency: currency);
  }
  final sign = amount > 0 ? '+' : '';
  return '$sign${formatMoney(amount, currency: currency)}';
}

/// Formats several per-currency totals as one line, e.g. `5 000 ₸ · 40 $`.
/// With [income] given, each total is signed like [formatSigned].
String formatTotals(Map<String, double> totals, {bool? income}) {
  if (totals.isEmpty) {
    return formatMoney(0);
  }
  return totals.entries
      .map(
        (entry) => income == null
            ? formatMoney(entry.value, currency: entry.key)
            : formatSigned(entry.value, income: income, currency: entry.key),
      )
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

/// Formats [date] in the interface language, e.g. `9 қазан 2026`.
String formatDate(DateTime date) {
  return '${date.day} ${AppStrings.monthNameInDate(date.month)} ${date.year}';
}

/// Formats the month of [date] with its year, e.g. `Қазан 2026`.
String formatMonthYear(DateTime date) {
  final name = AppStrings.monthName(date.month);
  final capital = name[0].toUpperCase() + name.substring(1);
  return '$capital ${date.year}';
}

/// A three-letter month label for chart axes, e.g. `қаз`.
String formatMonthShort(DateTime date) {
  return AppStrings.monthName(date.month).substring(0, 3);
}

final RegExp _plainDecimal = RegExp(r'^(\d+)(?:[.,](\d*))?$|^[.,](\d+)$');

/// [AppConstants.maxAmount] in cents.
final int _maxCents = (AppConstants.maxAmount * 100).round();

/// A value above [_maxCents] that is still safe to compare, for input with
/// too many digits to parse.
const int _overflowCents = 1000000000000000;

/// The cents of a plain typed decimal, or null when [input] is not one.
///
/// Spaces are ignored and a comma or a dot is the decimal mark. Digits after
/// the second decimal round half up, from the digits themselves rather than
/// through floating point, so `1.005` is `1.01`.
int? _plainCents(String input) {
  final match = _plainDecimal.firstMatch(input.replaceAll(RegExp(r'\s'), ''));
  if (match == null) {
    return null;
  }
  final whole = (match.group(1) ?? '').replaceFirst(RegExp(r'^0+'), '');
  if (whole.length > 13) {
    return _overflowCents;
  }
  final fraction = match.group(2) ?? match.group(3) ?? '';
  final padded = '${fraction}00'.substring(0, 2);
  final roundUp = fraction.length > 2 && fraction.codeUnitAt(2) >= 0x35;
  return (whole.isEmpty ? 0 : int.parse(whole)) * 100 +
      int.parse(padded) +
      (roundUp ? 1 : 0);
}

/// Parses a typed amount into a positive value with at most 2 decimals.
///
/// Returns null when [input] is not a plain decimal (no signs, exponents,
/// `NaN` or `Infinity`), rounds to zero, or exceeds [AppConstants.maxAmount].
double? parseAmount(String input) {
  final cents = _plainCents(input);
  if (cents == null || cents <= 0 || cents > _maxCents) {
    return null;
  }
  return cents / 100;
}

/// Whether [input] is a plain decimal larger than [AppConstants.maxAmount].
bool isAmountTooLarge(String input) {
  final cents = _plainCents(input);
  return cents != null && cents > _maxCents;
}

final RegExp _plainRate = RegExp(r'^(?:\d+(?:[.,]\d{0,6})?|[.,]\d{1,6})$');

/// The largest exchange rate that [parseRate] accepts.
const double _maxRate = 1000000;

/// Parses a typed exchange rate: a plain decimal with at most 6 decimals,
/// above zero and at most 1 000 000. The rate itself is never rounded.
double? parseRate(String input) {
  final cleaned = input.replaceAll(RegExp(r'\s'), '');
  if (!_plainRate.hasMatch(cleaned)) {
    return null;
  }
  final rate = double.parse(cleaned.replaceAll(',', '.'));
  return rate > 0 && rate <= _maxRate ? rate : null;
}

/// [amount] times [rate], rounded half up to whole cents.
///
/// Done on integers (cents times millionths of a unit) so that results on
/// exact halves do not depend on floating-point noise.
double convertAmount(double amount, double rate) {
  final cents = BigInt.from((amount * 100).round());
  final micros = BigInt.from((rate * 1000000).round());
  final million = BigInt.from(1000000);
  final converted = (cents * micros + million ~/ BigInt.two) ~/ million;
  return converted.toDouble() / 100;
}

/// Adds [amounts] as whole cents, so `0.1` ten times is exactly `1`.
double sumMoney(Iterable<double> amounts) {
  var cents = 0;
  for (final amount in amounts) {
    cents += (amount * 100).round();
  }
  return cents / 100;
}

final Random _random = Random();

/// Upper bound for the random part of an id.
///
/// A literal, not `1 << 32`: on the web bit shifts are 32-bit, so that
/// expression is 0 there and `nextInt` throws, which stopped cards from
/// being added at all.
const int _randomRange = 4294967296;

int _lastTime = 0;

/// A unique id for a new card, category or expense.
///
/// Ids grow with creation order (the time never goes back or repeats), so
/// sorting by id puts later items after earlier ones.
String generateId() {
  final now = DateTime.now().microsecondsSinceEpoch;
  _lastTime = now > _lastTime ? now : _lastTime + 1;
  return '$_lastTime-${_random.nextInt(_randomRange)}';
}
