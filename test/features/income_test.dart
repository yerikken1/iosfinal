import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket/core/constants/app_strings.dart';
import 'package:pocket/core/utils/formatters.dart';
import 'package:pocket/models/default_categories.dart';
import 'package:pocket/providers/finance_provider.dart';
import 'package:pocket/models/entry_kind.dart';
import 'package:pocket/widgets/cards/monthly_bar_chart.dart';
import 'package:pocket/widgets/statistics/category_donut_chart.dart';
import 'package:pocket/screens/statistics/statistics_screen.dart';

import '../support/fixtures.dart';
import '../support/pump_app.dart';

void main() {
  testWidgets('record a dollar income on a tenge card and keep it', (
    tester,
  ) async {
    final store = await createStore();
    FinanceProvider(store).addCard(
      cardName: 'Kaspi Gold',
      bankName: '',
      colorValue: 0xFFE53935,
      currency: 'KZT',
    );
    await pumpApp(tester, store);
    await openTab(tester, AppStrings.tabOperations);

    await tester.tap(find.text(AppStrings.tabIncomes));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.noIncomes), findsOneWidget);

    await tester.tap(find.text(AppStrings.addIncome));
    await tester.pumpAndSettle();
    // The income categories are offered, not the spending ones.
    expect(find.text('Жалақы'), findsOneWidget);
    expect(find.text('Тамақ'), findsNothing);
    await tester.tap(find.text('USD'));
    await tester.enterText(
      find.widgetWithText(TextFormField, AppStrings.amount),
      '200',
    );
    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();

    final shown = '+${formatMoney(200, currency: 'USD')}';
    expect(find.text(shown), findsNWidgets(2));
    await tester.tap(find.text(AppStrings.tabExpenses).first);
    await tester.pumpAndSettle();
    expect(find.text(shown), findsNothing);

    final restored = FinanceProvider(await reopenStore());
    expect(restored.incomes.single.categoryId, DefaultCategories.salary);
    expect(restored.currencyOf(restored.incomes.single), 'USD');
    expect(restored.expenses, isEmpty);
  });

  testWidgets('statistics draw income on its own, in a chosen currency', (
    tester,
  ) async {
    final store = await createStore();
    final finance = FinanceProvider(store);
    final card = finance.addCard(
      cardName: 'Kaspi Gold',
      bankName: '',
      colorValue: 0xFFE53935,
      currency: 'KZT',
    );
    finance.addExpense(
      cardId: card.id,
      categoryId: DefaultCategories.salary,
      amount: 96000,
      description: '',
      date: DateTime.now(),
      notes: '',
      kind: EntryKind.income,
    );
    await pumpApp(tester, store);
    await openTab(tester, AppStrings.tabStatistics);

    // Nothing was spent, so the expense side is empty.
    expect(find.text(AppStrings.noDataMonth), findsOneWidget);
    expect(find.byType(CategoryDonutChart), findsNothing);

    await tester.tap(find.text(AppStrings.kindIncome));
    await tester.pumpAndSettle();
    expect(find.byType(CategoryDonutChart), findsOneWidget);
    expect(find.text(formatMoney(96000)), findsWidgets);

    await tester.tap(find.text(r'USD $'));
    await tester.pumpAndSettle();
    expect(find.text(formatMoney(200, currency: 'USD')), findsWidgets);

    await tester.scrollUntilVisible(
      find.byType(MonthlyBarChart),
      300,
      scrollable: find
          .descendant(
            of: find.byType(StatisticsScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.byType(MonthlyBarChart), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('clearing the income categories leaves the expense chart alone', (
    tester,
  ) async {
    final store = await createStore();
    final finance = FinanceProvider(store);
    final card = finance.addCard(
      cardName: 'Kaspi Gold',
      bankName: '',
      colorValue: 0xFFE53935,
      currency: 'KZT',
    );
    for (final kind in EntryKind.values) {
      finance.addExpense(
        cardId: card.id,
        categoryId: kind == EntryKind.income
            ? DefaultCategories.salary
            : DefaultCategories.food,
        amount: 1000,
        description: '',
        date: DateTime.now(),
        notes: '',
        kind: kind,
      );
    }
    await pumpApp(tester, store, size: const Size(360, 1600));
    await openTab(tester, AppStrings.tabStatistics);

    await tester.tap(find.text(AppStrings.kindIncome));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.clearAll));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.noCategorySelected), findsOneWidget);

    await tester.tap(find.text(AppStrings.kindExpense));
    await tester.pumpAndSettle();
    expect(find.byType(CategoryDonutChart), findsOneWidget);
  });
}
