import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket/core/constants/app_strings.dart';
import 'package:pocket/core/utils/formatters.dart';
import 'package:pocket/data/models/default_categories.dart';
import 'package:pocket/features/statistics/widgets/category_donut_chart.dart';
import 'package:pocket/features/statistics/widgets/category_selection_list.dart';
import 'package:pocket/features/statistics/widgets/totals_banner.dart';
import 'package:pocket/providers/finance_provider.dart';

import '../support/fixtures.dart';
import '../support/pump_app.dart';

void main() {
  Future<void> openStatistics(
    WidgetTester tester, {
    Size size = const Size(360, 800),
  }) async {
    final store = await createStore();
    SpecExample(FinanceProvider(store), date: DateTime.now());
    await pumpApp(tester, store, size: size);
    await openTab(tester, AppStrings.tabStatistics);
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  String money(double amount) => formatMoney(amount);

  Finder inList(Finder finder) =>
      find.descendant(of: find.byType(CategorySelectionList), matching: finder);

  CategoryDonutChart chart(WidgetTester tester) =>
      tester.widget<CategoryDonutChart>(find.byType(CategoryDonutChart));

  testWidgets('shows the unified monthly totals of every card', (tester) async {
    await openStatistics(tester);

    expect(inList(find.text(money(12000))), findsNWidgets(2));
    expect(inList(find.text(money(1500))), findsOneWidget);
    expect(inList(find.text(money(25000))), findsOneWidget);
    expect(inList(find.text(money(7000))), findsOneWidget);
    expect(inList(find.text(money(40000))), findsOneWidget);
    expect(chart(tester).total, 97500);
    expect(chart(tester).shares.length, 6);
  });

  testWidgets('switching to one card updates chart, list and total', (
    tester,
  ) async {
    await openStatistics(tester);

    await tapVisible(tester, find.widgetWithText(ChoiceChip, 'Halyk'));

    expect(chart(tester).total, 35000);
    expect(chart(tester).shares.length, 3);
    expect(inList(find.text(money(25000))), findsOneWidget);
    expect(inList(find.text(money(40000))), findsNothing);

    await tapVisible(
      tester,
      find.widgetWithText(ChoiceChip, AppStrings.allCards),
    );
    expect(chart(tester).total, 97500);
  });

  testWidgets('deselecting categories filters the chart and the totals', (
    tester,
  ) async {
    await openStatistics(tester);

    expect(find.text(AppStrings.selectedTotal), findsNothing);

    await tapVisible(tester, inList(find.text('Саяхат')));
    await tapVisible(tester, inList(find.text('Білім')));
    await tapVisible(tester, inList(find.text('Ойын-сауық')));
    await tester.pumpAndSettle();

    expect(chart(tester).total, 25500);
    expect(chart(tester).shares.map((s) => s.category.id), {
      DefaultCategories.food,
      DefaultCategories.transport,
      DefaultCategories.shopping,
    });
    Finder inBanner(Finder finder) =>
        find.descendant(of: find.byType(TotalsBanner), matching: finder);
    expect(inBanner(find.text(AppStrings.selectedTotal)), findsOneWidget);
    expect(inBanner(find.text(money(25500))), findsOneWidget);
    expect(inBanner(find.text(AppStrings.monthTotal)), findsOneWidget);
    expect(inBanner(find.text(money(97500))), findsOneWidget);
  });

  testWidgets('the category selection is restored after a restart', (
    tester,
  ) async {
    await openStatistics(tester);
    await tapVisible(tester, inList(find.text('Саяхат')));
    await tester.pumpAndSettle();
    expect(chart(tester).total, 57500);

    await pumpApp(tester, await reopenStore());
    await openTab(tester, AppStrings.tabStatistics);

    expect(chart(tester).total, 57500);
  });

  testWidgets('going to an empty month shows the empty state', (tester) async {
    await openStatistics(tester);

    await tester.tap(find.byTooltip(AppStrings.previousMonth));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.noDataMonth), findsOneWidget);
    expect(find.byType(CategoryDonutChart), findsNothing);
  });

  for (final size in [const Size(360, 800), const Size(1024, 768)]) {
    testWidgets('renders without overflow at ${size.width}x${size.height}', (
      tester,
    ) async {
      await openStatistics(tester, size: size);

      expect(find.byType(CategoryDonutChart), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
