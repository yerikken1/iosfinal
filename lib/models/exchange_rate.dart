/// How many tenge one unit of a foreign currency costs.
class ExchangeRate {
  const ExchangeRate({required this.code, required this.tengePerUnit});

  /// Reads the rate of [code] from the API's `rates` object, which holds how
  /// much of every currency one US dollar buys.
  ///
  /// JSON numbers without a fraction arrive as `int` (the API sends
  /// `"USD": 1`), so a plain `as double` would throw. `as num` accepts both
  /// and `toDouble()` gives one type to work with.
  factory ExchangeRate.fromJson(String code, Map<String, dynamic> rates) {
    final price = (rates[code] as num).toDouble();
    final tenge = (rates['KZT'] as num).toDouble();
    return ExchangeRate(code: code, tengePerUnit: tenge / price);
  }

  final String code;
  final double tengePerUnit;
}
