import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket/core/constants/app_strings.dart';
import 'package:pocket/providers/finance_provider.dart';
import 'package:pocket/routing/app_routes.dart';
import 'package:pocket/screens/cards/card_detail_screen.dart';
import 'package:pocket/screens/not_found/not_found_screen.dart';
import 'package:pocket/screens/shell/app_shell.dart';

import '../support/fixtures.dart';
import '../support/pump_app.dart';

/// Delivers [link] to the running app as the platform does for a deep link.
Future<void> receiveLink(WidgetTester tester, String link) async {
  final message = const JSONMethodCodec().encodeMethodCall(
    MethodCall('pushRouteInformation', <String, dynamic>{'location': link}),
  );
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/navigation',
    message,
    (_) {},
  );
  await tester.pumpAndSettle();
}

void main() {
  group('AppRoutes', () {
    test('builds a pocket:// link and reads the id back from its route', () {
      final link = Uri.parse(AppRoutes.cardLink('abc 1'));

      expect(link.scheme, 'pocket');
      expect(link.host, 'app');
      expect(AppRoutes.cardIdOf(link.path), 'abc 1');
      expect(AppRoutes.cardIdOf(AppRoutes.cardRoute('abc 1')), 'abc 1');
    });

    test('only /card/<id> is a card route', () {
      expect(AppRoutes.cardIdOf('/card/42'), '42');
      expect(AppRoutes.cardIdOf('/card/42?utm=x'), '42');
      expect(AppRoutes.cardIdOf('/'), isNull);
      expect(AppRoutes.cardIdOf('/card'), isNull);
      expect(AppRoutes.cardIdOf('/card/'), isNull);
      expect(AppRoutes.cardIdOf('/card/1/extra'), isNull);
      expect(AppRoutes.cardIdOf('/store/product/1'), isNull);
      expect(AppRoutes.cardIdOf(null), isNull);
      expect(AppRoutes.cardIdOf('http://[bad'), isNull);
    });
  });

  group('deep links', () {
    testWidgets('a link while the app runs opens that card', (tester) async {
      final store = await createStore();
      final finance = FinanceProvider(store);
      SpecExample(finance, date: DateTime.now());
      await pumpApp(tester, store);
      expect(find.byType(CardDetailScreen), findsNothing);

      await receiveLink(tester, AppRoutes.cardLink(finance.cards[1].id));

      expect(find.byType(CardDetailScreen), findsOneWidget);
      expect(find.text(finance.cards[1].cardName), findsWidgets);
      expect(tester.takeException(), isNull);

      // Back returns to the shell instead of leaving the app.
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(AppShell), findsOneWidget);
      expect(find.byType(CardDetailScreen), findsNothing);
    });

    testWidgets('a link for a card that does not exist shows not found', (
      tester,
    ) async {
      final store = await createStore();
      SpecExample(FinanceProvider(store), date: DateTime.now());
      await pumpApp(tester, store);

      await receiveLink(tester, 'pocket://app/card/no-such-card');

      expect(find.byType(NotFoundScreen), findsOneWidget);
      expect(find.byType(CardDetailScreen), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a link with an unknown path shows not found, no crash', (
      tester,
    ) async {
      final store = await createStore();
      await pumpApp(tester, store);

      await receiveLink(tester, 'pocket://app/store/product/7');

      expect(find.byType(NotFoundScreen), findsOneWidget);
      expect(find.text(AppStrings.notFoundTitle), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('launching from a link opens the card above the shell', (
      tester,
    ) async {
      final store = await createStore();
      final finance = FinanceProvider(store);
      SpecExample(finance, date: DateTime.now());
      tester.platformDispatcher.defaultRouteNameTestValue = AppRoutes.cardRoute(
        finance.cards.first.id,
      );
      addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);

      await pumpApp(tester, store);

      expect(find.byType(CardDetailScreen), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(AppShell), findsOneWidget);
    });

    testWidgets('launching from a broken link just opens the shell', (
      tester,
    ) async {
      final store = await createStore();
      tester.platformDispatcher.defaultRouteNameTestValue = '/nonsense/path';
      addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);

      await pumpApp(tester, store);

      expect(find.byType(AppShell), findsOneWidget);
      expect(find.byType(NotFoundScreen), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the copy button puts a working link on the clipboard', (
      tester,
    ) async {
      final store = await createStore();
      final finance = FinanceProvider(store);
      SpecExample(finance, date: DateTime.now());
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pumpApp(tester, store);
      await tester.tap(find.text('Kaspi Gold').first);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip(AppStrings.copyLink));
      await tester.pumpAndSettle();

      expect(copied, AppRoutes.cardLink(finance.cards.first.id));
      expect(find.text(AppStrings.linkCopied), findsOneWidget);
    });
  });
}
