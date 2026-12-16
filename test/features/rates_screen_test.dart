import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pocket/core/constants/app_strings.dart';
import 'package:pocket/core/utils/formatters.dart';

import '../support/fixtures.dart';
import '../support/pump_app.dart';

void main() {
  String tenge(double amount) => formatMoney(amount, currency: 'KZT');

  testWidgets('nothing is downloaded before the rates tab is opened', (
    tester,
  ) async {
    var requests = 0;
    final client = MockClient((_) async {
      requests++;
      return http.Response(ratesResponseBody, 200);
    });
    await pumpApp(tester, await createStore(), client: client);

    expect(requests, 0);
    await openTab(tester, AppStrings.tabRates);
    expect(requests, 1);
  });

  testWidgets('shows a loading indicator, then the list of rates', (
    tester,
  ) async {
    final answer = Completer<http.Response>();
    final client = MockClient((_) => answer.future);
    await pumpApp(tester, await createStore(), client: client);

    await tester.tap(find.text(AppStrings.tabRates));
    await tester.pump();
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    answer.complete(http.Response(ratesResponseBody, 200));
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('1 USD'), findsOneWidget);
    expect(find.text(tenge(480)), findsOneWidget);
    expect(find.text('1 EUR'), findsOneWidget);
    expect(find.text(tenge(600)), findsOneWidget);
  });

  testWidgets('without internet it shows the error, and Retry reloads', (
    tester,
  ) async {
    var online = false;
    final client = MockClient((_) async {
      if (!online) {
        throw const SocketException('offline');
      }
      return http.Response(ratesResponseBody, 200);
    });
    await pumpApp(tester, await createStore(), client: client);

    await openTab(tester, AppStrings.tabRates);
    expect(find.text(AppStrings.ratesNoInternet), findsOneWidget);
    expect(find.text('1 USD'), findsNothing);

    online = true;
    await tester.tap(find.text(AppStrings.retry));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.ratesNoInternet), findsNothing);
    expect(find.text('1 USD'), findsOneWidget);
  });

  testWidgets('a server failure has its own message', (tester) async {
    final client = MockClient((_) async => http.Response('oops', 500));
    await pumpApp(tester, await createStore(), client: client);

    await openTab(tester, AppStrings.tabRates);

    expect(find.text(AppStrings.ratesServerError), findsOneWidget);
    expect(find.text(AppStrings.retry), findsOneWidget);
  });

  testWidgets('pulling the list down downloads the rates again', (
    tester,
  ) async {
    var requests = 0;
    final client = MockClient((_) async {
      requests++;
      final body = requests == 1
          ? ratesResponseBody
          : ratesResponseBody.replaceFirst('"KZT":480', '"KZT":500');
      return http.Response(body, 200);
    });
    await pumpApp(tester, await createStore(), client: client);
    await openTab(tester, AppStrings.tabRates);
    expect(find.text(tenge(480)), findsOneWidget);

    await tester.fling(find.text('1 USD'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(requests, 2);
    expect(find.text(tenge(500)), findsOneWidget);
  });

  for (final size in [const Size(360, 800), const Size(1024, 768)]) {
    testWidgets('rates render without overflow at $size', (tester) async {
      await pumpApp(tester, await createStore(), size: size);
      await openTab(tester, AppStrings.tabRates);

      expect(tester.takeException(), isNull);
    });
  }
}
