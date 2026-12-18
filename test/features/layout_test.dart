import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket/core/constants/app_constants.dart';
import 'package:pocket/core/constants/app_strings.dart';
import 'package:pocket/models/default_categories.dart';
import 'package:pocket/providers/finance_provider.dart';
import 'package:pocket/screens/cards/card_detail_screen.dart';
import 'package:pocket/widgets/cards/monthly_bar_chart.dart';

import '../support/fixtures.dart';
import '../support/pump_app.dart';

void main() {
  const sizes = [Size(360, 800), Size(1024, 768)];

  for (final size in sizes) {
    final label = '${size.width.toInt()}x${size.height.toInt()}';

    testWidgets('every tab renders without overflow at $label', (tester) async {
      final store = await createStore();
      SpecExample(FinanceProvider(store), date: DateTime.now());
      await pumpApp(tester, store, size: size);

      for (final tab in [
        AppStrings.tabCards,
        AppStrings.tabOperations,
        AppStrings.tabStatistics,
        AppStrings.tabSettings,
      ]) {
        await openTab(tester, tab);
        expect(tester.takeException(), isNull, reason: tab);
      }
    });

    testWidgets('card detail shows only its own card at $label', (
      tester,
    ) async {
      final store = await createStore();
      SpecExample(FinanceProvider(store), date: DateTime.now());
      await pumpApp(tester, store, size: size);

      await tester.tap(find.text('Kaspi Gold').first);
      await tester.pumpAndSettle();

      expect(find.byType(CardDetailScreen), findsOneWidget);
      // The charts are below the balance, so scroll down to them.
      await tester.scrollUntilVisible(
        find.byType(MonthlyBarChart),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.byType(MonthlyBarChart), findsOneWidget);
      expect(find.text('Тамақ'), findsWidgets);
      expect(find.text('Саяхат'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  for (final scale in [1.3, 2.0]) {
    testWidgets('a bank card fits with the system font at x$scale', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final store = await createStore();
      SpecExample(FinanceProvider(store), date: DateTime.now());
      await pumpApp(tester, store);
      expect(tester.takeException(), isNull, reason: 'card list');

      await tester.tap(find.text('Kaspi Gold').first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'card detail');
    });
  }

  testWidgets('the expense form fits long names on a narrow phone', (
    tester,
  ) async {
    final store = await createStore();
    final finance = FinanceProvider(store);
    finance.addCard(
      // The longest name the card form allows.
      cardName: 'W' * AppConstants.maxCardNameLength,
      bankName: '',
      colorValue: 0xFFE53935,
      currency: 'KZT',
    );
    finance.addCategory(
      name: 'W' * AppConstants.maxCategoryNameLength,
      colorValue: 0xFFE53935,
      iconKey: 'restaurant',
    );
    await pumpApp(tester, store, size: const Size(320, 568));
    await openTab(tester, AppStrings.tabOperations);

    await tester.tap(find.text(AppStrings.addExpense).last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // The long category must fit once it is the selected one, too.
    await tester.tap(find.text(DefaultCategories.create().first.name));
    await tester.pumpAndSettle();
    await tester.tap(find.text('W' * AppConstants.maxCategoryNameLength).last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('the largest allowed amount fits on a phone in every view', (
    tester,
  ) async {
    final store = await createStore();
    final finance = FinanceProvider(store);
    final card = finance.addCard(
      cardName: 'Kaspi Gold',
      bankName: 'Kaspi',
      colorValue: 0xFFE53935,
      currency: 'KZT',
    );
    for (final category in [DefaultCategories.food, DefaultCategories.travel]) {
      finance.addExpense(
        cardId: card.id,
        categoryId: category,
        amount: AppConstants.maxAmount,
        description: 'Максимум',
        date: DateTime.now(),
        notes: '',
      );
    }
    await pumpApp(tester, store);

    for (final tab in [
      AppStrings.tabCards,
      AppStrings.tabOperations,
      AppStrings.tabStatistics,
    ]) {
      await openTab(tester, tab);
      expect(tester.takeException(), isNull, reason: tab);
    }

    await openTab(tester, AppStrings.tabCards);
    await tester.tap(find.text('Kaspi Gold').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'card detail');
  });
}
