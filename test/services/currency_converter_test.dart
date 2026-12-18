import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pocket/models/entry_kind.dart';
import 'package:pocket/models/expense.dart';
import 'package:pocket/providers/rates_provider.dart';
import 'package:pocket/services/analytics_service.dart';
import 'package:pocket/services/currency_converter.dart';
import 'package:pocket/services/exchange_rate_service.dart';

import '../support/fixtures.dart';

Expense record(double amount, String currency, EntryKind kind) => Expense(
  id: '$amount$currency',
  cardId: 'card',
  categoryId: 'category',
  amount: amount,
  description: '',
  date: DateTime(2026, 10, 5),
  kind: kind,
  currency: currency,
);

ExchangeRateService service(Future<http.Response> Function() answer) =>
    ExchangeRateService(client: MockClient((_) => answer()));

void main() {
  const converter = CurrencyConverter({'USD': 480, 'EUR': 600});
  final records = [
    record(300000, 'KZT', EntryKind.income),
    record(200, 'USD', EntryKind.income),
    record(50, 'EUR', EntryKind.expense),
  ];

  double? balanceIn(CurrencyConverter converter, String currency) {
    final converted = converter.convertAll(
      records,
      currency,
      (e) => e.currency,
    );
    return converted == null ? null : AnalyticsService.net(converted);
  }

  test('the balance is shown in any of the three currencies', () {
    expect(balanceIn(converter, 'KZT'), 366000);
    expect(balanceIn(converter, 'USD'), 762.5);
    expect(balanceIn(converter, 'EUR'), 610);
  });

  test('sums per original currency need no rates', () {
    expect(AnalyticsService.netByCurrency(records, (e) => e.currency), {
      'KZT': 300000,
      'USD': 200,
      'EUR': -50,
    });
  });

  test('a missing rate gives nothing rather than a wrong sum', () {
    const none = CurrencyConverter({});

    expect(balanceIn(none, 'KZT'), isNull);
    expect(none.convert(5, from: 'USD', to: 'USD'), 5);
  });

  test('downloaded rates are kept for the next launch', () async {
    final first = RatesProvider(
      service(() async => http.Response(ratesResponseBody, 200)),
      await createStore(),
    );
    await first.updateOnce();

    expect(first.converter.convert(1, from: 'USD', to: 'KZT'), 480);
    // The rates screen has not been opened, so its state is untouched.
    expect(first.status, RatesStatus.loading);
    expect(first.rates, isEmpty);

    final offline = RatesProvider(
      service(() async => throw http.ClientException('offline')),
      await reopenStore(),
    );
    await offline.updateOnce();

    expect(offline.converter.convert(1, from: 'EUR', to: 'KZT'), 600);
    expect(offline.ratesDate, isNotNull);
  });

  test('offline with nothing saved there is no rate', () async {
    final provider = RatesProvider(
      service(() async => throw http.ClientException('offline')),
      await createStore(),
    );
    await provider.updateOnce();

    expect(provider.converter.convert(1, from: 'USD', to: 'KZT'), isNull);
    expect(provider.ratesDate, isNull);
  });
}
