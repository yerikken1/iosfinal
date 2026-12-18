import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/exchange_rate.dart';
import 'token_store.dart';

/// Why the rates could not be loaded.
enum RatesError { noInternet, timeout, server, invalidKey }

class RatesException implements Exception {
  const RatesException(this.error);

  final RatesError error;
}

/// Downloads currency rates from ExchangeRate-API.
///
/// Without a token it uses the free open endpoint, which needs no key. When
/// the user saved a personal API key (kept encrypted in the [TokenStore]) the
/// keyed endpoint is used instead.
class ExchangeRateService {
  ExchangeRateService({
    http.Client? client,
    this.tokens,
    this.timeout = const Duration(seconds: 10),
  }) : _client = client ?? http.Client();

  final http.Client _client;

  /// Where the optional API key is read from on every request.
  final TokenStore? tokens;
  final Duration timeout;

  static final Uri _openUrl = Uri.parse(
    'https://open.er-api.com/v6/latest/USD',
  );

  static Uri _keyedUrl(String key) => Uri(
    scheme: 'https',
    host: 'v6.exchangerate-api.com',
    pathSegments: ['v6', key, 'latest', 'USD'],
  );

  /// The currencies shown in the app, in display order.
  static const List<String> codes = [
    'USD',
    'EUR',
    'RUB',
    'CNY',
    'GBP',
    'TRY',
    'KGS',
  ];

  /// Loads the current rates. Every failure is thrown as a [RatesException].
  Future<List<ExchangeRate>> fetchRates() async {
    try {
      final key = await tokens?.read();
      final hasKey = key != null && key.isNotEmpty;
      final response = await _client
          .get(hasKey ? _keyedUrl(key) : _openUrl)
          .timeout(timeout);
      if (hasKey &&
          (response.statusCode == 401 || response.statusCode == 403)) {
        throw const RatesException(RatesError.invalidKey);
      }
      if (response.statusCode != 200) {
        throw const RatesException(RatesError.server);
      }
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      // The open endpoint calls the table "rates", the keyed one
      // "conversion_rates".
      final rates =
          (body['rates'] ?? body['conversion_rates']) as Map<String, dynamic>;
      return [for (final code in codes) ExchangeRate.fromJson(code, rates)];
    } on SocketException {
      // No network: Wi-Fi is off, airplane mode, DNS failure.
      throw const RatesException(RatesError.noInternet);
    } on IOException {
      // Also no usable network: a failed secure handshake (a Wi-Fi login
      // page, a wrong device clock) reaches us unwrapped by package:http.
      throw const RatesException(RatesError.noInternet);
    } on http.ClientException {
      // The same situation in a browser, where there are no sockets.
      throw const RatesException(RatesError.noInternet);
    } on TimeoutException {
      throw const RatesException(RatesError.timeout);
    } on FormatException {
      // The answer is not JSON.
      throw const RatesException(RatesError.server);
    } on TypeError {
      // The answer is JSON of an unexpected shape.
      throw const RatesException(RatesError.server);
    }
  }
}
