/// A currency a card can be tracked in.
class Currency {
  const Currency(this.code, this.symbol);

  final String code;
  final String symbol;

  /// Currencies offered in the card form; KZT comes first.
  static const List<Currency> all = [
    Currency('KZT', '₸'),
    Currency('USD', r'$'),
    Currency('EUR', '€'),
    Currency('RUB', '₽'),
  ];

  /// The currencies amounts are entered in and shown in.
  static const List<String> accountCodes = ['KZT', 'USD', 'EUR'];

  /// [accountCodes], plus [extra] when it is another currency (a ruble card).
  static List<String> withAccountCodes(String? extra) => [
    ...accountCodes,
    if (extra != null && !accountCodes.contains(extra)) extra,
  ];

  /// The symbol for [code], or the code itself when it is unknown.
  static String symbolOf(String code) {
    for (final currency in all) {
      if (currency.code == code) {
        return currency.symbol;
      }
    }
    return code;
  }
}
