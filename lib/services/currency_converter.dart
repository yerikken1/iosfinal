import '../core/constants/app_constants.dart';
import '../models/expense.dart';

/// Converts amounts between currencies at the current rates, through tenge.
class CurrencyConverter {
  const CurrencyConverter(this.tengePerUnit);

  /// How many tenge one unit of each foreign currency costs.
  final Map<String, double> tengePerUnit;

  double? _rate(String code) =>
      code == AppConstants.defaultCurrency ? 1 : tengePerUnit[code];

  /// [amount] of [from] expressed in [to], rounded to whole cents:
  /// `amount × tenge per [from] ÷ tenge per [to]`.
  ///
  /// Null when a needed rate is unknown.
  double? convert(double amount, {required String from, required String to}) {
    if (from == to) {
      return amount;
    }
    final source = _rate(from);
    final target = _rate(to);
    if (source == null || target == null) {
      return null;
    }
    return (amount * source / target * 100).round() / 100;
  }

  /// Copies of [records] with every amount in [to], so totals and charts can
  /// add them up. Records without a currency (their card is gone) are left out.
  ///
  /// Null when any of them cannot be converted: a total that silently skips
  /// records would be wrong.
  List<Expense>? convertAll(
    Iterable<Expense> records,
    String to,
    String? Function(Expense) currencyOf,
  ) {
    final result = <Expense>[];
    for (final record in records) {
      final from = currencyOf(record);
      if (from == null) {
        continue;
      }
      final amount = convert(record.amount, from: from, to: to);
      if (amount == null) {
        return null;
      }
      result.add(record.copyWith(amount: amount, currency: to));
    }
    return result;
  }
}
