import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/exchange_rate.dart';

/// Why the rates could not be loaded.
enum RatesError { noInternet, timeout, server }

class RatesException implements Exception {
  const RatesException(this.error);

  final RatesError error;
}

/// Downloads currency rates from the free ExchangeRate-API (no key needed).
class ExchangeRateService {
  ExchangeRateService({
    http.Client? client,
    this.timeout = const Duration(seconds: 10),
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;

  static final Uri _url = Uri.parse('https://open.er-api.com/v6/latest/USD');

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
      final response = await _client.get(_url).timeout(timeout);
      if (response.statusCode != 200) {
        throw const RatesException(RatesError.server);
      }
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final rates = body['rates'] as Map<String, dynamic>;
      return [for (final code in codes) ExchangeRate.fromJson(code, rates)];
    } on SocketException {
      // No network: Wi-Fi is off, airplane mode, DNS failure.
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
