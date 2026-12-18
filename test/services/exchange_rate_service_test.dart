import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pocket/models/exchange_rate.dart';
import 'package:pocket/services/exchange_rate_service.dart';

import '../support/fixtures.dart';

void main() {
  group('ExchangeRate.fromJson', () {
    test('converts the price of the currency into tenge', () {
      final rate = ExchangeRate.fromJson('EUR', {'EUR': 0.8, 'KZT': 480.0});

      expect(rate.code, 'EUR');
      expect(rate.tengePerUnit, closeTo(600, 1e-9));
    });

    test('accepts whole numbers, which the server sends as int', () {
      final rate = ExchangeRate.fromJson('USD', {'USD': 1, 'KZT': 467});

      expect(rate.tengePerUnit, 467.0);
    });
  });

  group('ExchangeRateService', () {
    Future<List<ExchangeRate>> fetchWith(MockClientHandler handler) =>
        ExchangeRateService(client: MockClient(handler)).fetchRates();

    Matcher failsWith(RatesError error) =>
        throwsA(isA<RatesException>().having((e) => e.error, 'error', error));

    test('requests the cloud API and parses every shown currency', () async {
      Uri? requested;
      final rates = await fetchWith((request) async {
        requested = request.url;
        return http.Response(ratesResponseBody, 200);
      });

      expect(requested, Uri.parse('https://open.er-api.com/v6/latest/USD'));
      expect(rates.map((r) => r.code), ExchangeRateService.codes);
      expect(rates.first.tengePerUnit, 480.0);
    });

    test('a SocketException means there is no internet', () {
      expect(
        fetchWith((_) async => throw const SocketException('offline')),
        failsWith(RatesError.noInternet),
      );
    });

    test('a failed secure handshake means there is no usable internet', () {
      // A Wi-Fi login page or a wrong device clock; http lets this through.
      expect(
        fetchWith((_) async => throw const HandshakeException('bad cert')),
        failsWith(RatesError.noInternet),
      );
    });

    test('a ClientException (what a browser throws) means no internet', () {
      expect(
        fetchWith((_) async => throw http.ClientException('failed to fetch')),
        failsWith(RatesError.noInternet),
      );
    });

    test('a request that hangs is a timeout', () {
      final service = ExchangeRateService(
        client: MockClient((_) => Completer<http.Response>().future),
        timeout: const Duration(milliseconds: 20),
      );

      expect(service.fetchRates(), failsWith(RatesError.timeout));
    });

    test('a status other than 200 is a server error', () {
      expect(
        fetchWith((_) async => http.Response('oops', 500)),
        failsWith(RatesError.server),
      );
    });

    test('a body that is not JSON is a server error', () {
      expect(
        fetchWith((_) async => http.Response('<html>', 200)),
        failsWith(RatesError.server),
      );
    });

    test('a body without the expected rates is a server error', () {
      expect(
        fetchWith((_) async => http.Response('{"rates": {"USD": 1}}', 200)),
        failsWith(RatesError.server),
      );
    });
  });
}
