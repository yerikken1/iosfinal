import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pocket/app.dart';
import 'package:pocket/core/constants/app_strings.dart';
import 'package:pocket/models/app_language.dart';
import 'package:pocket/services/exchange_rate_service.dart';
import 'package:pocket/services/local_store.dart';
import 'package:pocket/services/token_store.dart';

import 'fixtures.dart';

/// Pumps the whole app on a screen of [size] logical pixels.
///
/// Network requests go to [client]; without one they get a successful answer.
Future<void> pumpApp(
  WidgetTester tester,
  LocalStore store, {
  Size size = const Size(360, 800),
  http.Client? client,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // The language is app-wide, so one test must not leak it into the next.
  addTearDown(() => AppStrings.language = AppLanguage.kk);

  await tester.pumpWidget(
    PocketApp(
      store: store,
      tokenStore: MemoryTokenStore(),
      ratesService: ExchangeRateService(
        client:
            client ??
            MockClient((_) async => http.Response(ratesResponseBody, 200)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Taps the bottom navigation destination with [label].
Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}
