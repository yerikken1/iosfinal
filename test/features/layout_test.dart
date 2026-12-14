import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:pocket/core/constants/app_constants.dart';
import 'package:pocket/core/constants/app_strings.dart';
import 'package:pocket/data/models/default_categories.dart';
import 'package:pocket/features/cards/card_detail_screen.dart';
import 'package:pocket/features/cards/widgets/monthly_bar_chart.dart';
import 'package:pocket/providers/finance_provider.dart';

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
        AppStrings.tabExpenses,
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
      expect(find.byType(MonthlyBarChart), findsOneWidget);
      expect(find.text('Тамақ'), findsWidgets);
      expect(find.text('Саяхат'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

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
      AppStrings.tabExpenses,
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
