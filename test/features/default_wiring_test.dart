import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pocket/app.dart';
import 'package:pocket/core/constants/app_strings.dart';

import '../support/fixtures.dart';
import '../support/pump_app.dart';

/// The app as `main()` builds it: no token store and no rates service are
/// passed, so the real SecureTokenStore (over the mocked platform plugin)
/// feeds the real ExchangeRateService. Only the HTTP client is replaced.
void main() {
  testWidgets('Loading, Success, Error and Retry work with the defaults', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({});
    final store = await createStore();
    final hosts = <String>[];
    var online = false;
    final client = MockClient((request) async {
      hosts.add(request.url.host);
      if (!online) {
        throw const SocketException('offline');
      }
      return http.Response(ratesResponseBody, 200);
    });

    await http.runWithClient(() async {
      tester.view
        ..physicalSize = const Size(360, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(PocketApp(store: store));
      await tester.pumpAndSettle();

      await openTab(tester, AppStrings.tabRates);
      expect(find.text(AppStrings.ratesNoInternet), findsOneWidget);
      expect(find.text(AppStrings.retry), findsOneWidget);

      online = true;
      await tester.tap(find.text(AppStrings.retry));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.ratesNoInternet), findsNothing);
      expect(find.text('1 USD'), findsOneWidget);
      expect(hosts, everyElement('open.er-api.com'));
      expect(tester.takeException(), isNull);
    }, () => client);
  });

  testWidgets('a key saved in secure storage is used by the default wiring', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({'api_token': 'abcdef123456'});
    final store = await createStore();
    final hosts = <String>[];
    final client = MockClient((request) async {
      hosts.add(request.url.host);
      return http.Response(
        '{"result":"success","conversion_rates":{"USD":1,"EUR":0.8,"RUB":80,'
        '"CNY":6,"GBP":0.75,"TRY":48,"KGS":96,"KZT":480}}',
        200,
      );
    });

    await http.runWithClient(() async {
      tester.view
        ..physicalSize = const Size(360, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(PocketApp(store: store));
      await tester.pumpAndSettle();

      await openTab(tester, AppStrings.tabRates);

      expect(hosts, ['v6.exchangerate-api.com']);
      expect(find.text('1 USD'), findsOneWidget);
    }, () => client);
  });
}
