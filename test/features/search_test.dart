import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket/core/constants/app_strings.dart';
import 'package:pocket/core/utils/debouncer.dart';
import 'package:pocket/models/default_categories.dart';
import 'package:pocket/providers/finance_provider.dart';
import 'package:pocket/services/analytics_service.dart';

import '../support/fixtures.dart';
import '../support/pump_app.dart';

void main() {
  group('Debouncer', () {
    testWidgets('runs only the last call, after the delay', (tester) async {
      final debouncer = Debouncer(delay: const Duration(milliseconds: 300));
      final calls = <String>[];

      debouncer.run(() => calls.add('a'));
      await tester.pump(const Duration(milliseconds: 200));
      debouncer.run(() => calls.add('b'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(calls, isEmpty);

      await tester.pump(const Duration(milliseconds: 100));
      expect(calls, ['b']);
      debouncer.dispose();
    });

    testWidgets('a cancelled call never runs', (tester) async {
      final debouncer = Debouncer();
      var called = false;

      debouncer.run(() => called = true);
      debouncer.cancel();
      await tester.pump(const Duration(seconds: 1));

      expect(called, isFalse);
    });
  });

  group('AnalyticsService.filter query', () {
    late FinanceProvider finance;

    setUp(() async {
      finance = FinanceProvider(await createStore());
      final card = finance.addCard(
        cardName: 'Kaspi Gold',
        bankName: '',
        colorValue: 0xFFE53935,
        currency: 'KZT',
      );
      finance.addExpense(
        cardId: card.id,
        categoryId: DefaultCategories.food,
        amount: 500,
        description: 'Lunch',
        date: DateTime(2026, 10, 5),
        notes: 'with Aigerim',
      );
      finance.addExpense(
        cardId: card.id,
        categoryId: DefaultCategories.transport,
        amount: 300,
        description: 'Taxi',
        date: DateTime(2026, 10, 6),
        notes: '',
      );
    });

    test('matches the description, ignoring case', () {
      final found = AnalyticsService.filter(finance.expenses, query: 'LUNCH');
      expect(found.single.description, 'Lunch');
    });

    test('matches the notes', () {
      final found = AnalyticsService.filter(finance.expenses, query: 'aigerim');
      expect(found.single.description, 'Lunch');
    });

    test('an empty or blank query matches everything', () {
      expect(AnalyticsService.filter(finance.expenses, query: '').length, 2);
      expect(AnalyticsService.filter(finance.expenses, query: '  ').length, 2);
    });

    test('combines with the other filters', () {
      final found = AnalyticsService.filter(
        finance.expenses,
        query: 'a',
        categoryId: DefaultCategories.transport,
      );
      expect(found.single.description, 'Taxi');
    });
  });

  group('search box on the expenses tab', () {
    Future<void> openWithTwoExpenses(WidgetTester tester) async {
      final store = await createStore();
      final finance = FinanceProvider(store);
      final card = finance.addCard(
        cardName: 'Kaspi Gold',
        bankName: '',
        colorValue: 0xFFE53935,
        currency: 'KZT',
      );
      final now = DateTime.now();
      finance.addExpense(
        cardId: card.id,
        categoryId: DefaultCategories.food,
        amount: 500,
        description: 'Lunch',
        date: now,
        notes: '',
      );
      finance.addExpense(
        cardId: card.id,
        categoryId: DefaultCategories.transport,
        amount: 300,
        description: 'Taxi',
        date: now,
        notes: '',
      );
      await pumpApp(tester, store);
      await openTab(tester, AppStrings.tabOperations);
    }

    testWidgets('filters the list only after the typing pause', (tester) async {
      await openWithTwoExpenses(tester);
      expect(find.text('Lunch'), findsOneWidget);
      expect(find.text('Taxi'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'taxi');
      await tester.pump(const Duration(milliseconds: 100));
      // Still inside the debounce window: nothing is filtered yet.
      expect(find.text('Lunch'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 250));
      await tester.pumpAndSettle();
      expect(find.text('Lunch'), findsNothing);
      expect(find.text('Taxi'), findsOneWidget);
    });

    testWidgets('only the last of several quick keystrokes counts', (
      tester,
    ) async {
      await openWithTwoExpenses(tester);

      await tester.enterText(find.byType(TextField), 'lu');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.enterText(find.byType(TextField), 'taxi');
      await tester.pump(const Duration(milliseconds: 200));
      // 'lu' would have fired by now if it had not been replaced.
      expect(find.text('Lunch'), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 150));
      await tester.pumpAndSettle();
      expect(find.text('Lunch'), findsNothing);
      expect(find.text('Taxi'), findsOneWidget);
    });

    testWidgets('the clear button restores the list at once', (tester) async {
      await openWithTwoExpenses(tester);
      await tester.enterText(find.byType(TextField), 'taxi');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.text('Lunch'), findsNothing);

      await tester.tap(find.byTooltip(AppStrings.clearSearch));
      await tester.pumpAndSettle();

      expect(find.text('Lunch'), findsOneWidget);
      expect(find.text('Taxi'), findsOneWidget);
    });

    testWidgets('no match shows the empty state and reset clears the query', (
      tester,
    ) async {
      await openWithTwoExpenses(tester);
      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.noExpenses), findsOneWidget);

      await tester.tap(find.text(AppStrings.resetFilters));
      await tester.pumpAndSettle();

      expect(find.text('Lunch'), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
    });

    testWidgets('fits a small phone without overflow', (tester) async {
      final store = await createStore();
      await pumpApp(tester, store, size: const Size(320, 480));
      await openTab(tester, AppStrings.tabOperations);
      await tester.enterText(find.byType(TextField), 'a long search text');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
