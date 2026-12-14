import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket/core/constants/app_strings.dart';
import 'package:pocket/features/statistics/widgets/category_selection_list.dart';

import '../support/fixtures.dart';
import '../support/pump_app.dart';

void main() {
  testWidgets('add a card and an expense, see it everywhere, restart', (
    tester,
  ) async {
    final store = await createStore();
    await pumpApp(tester, store);

    expect(find.text(AppStrings.noCards), findsOneWidget);

    await tester.tap(find.text(AppStrings.addCard));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, AppStrings.cardName),
      'Kaspi Gold',
    );
    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();

    expect(find.text('Kaspi Gold'), findsOneWidget);
    expect(find.text(AppStrings.noCards), findsNothing);

    await openTab(tester, AppStrings.tabExpenses);
    await tester.tap(find.text(AppStrings.addExpense));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, AppStrings.amount),
      '5000',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, AppStrings.description),
      'Түскі ас',
    );
    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();

    expect(find.text('Түскі ас'), findsOneWidget);

    await openTab(tester, AppStrings.tabStatistics);
    expect(find.byType(CategorySelectionList), findsOneWidget);
    expect(find.text('Тамақ'), findsWidgets);
    expect(find.text('5 000 ₸'), findsWidgets);

    await pumpApp(tester, await reopenStore());
    expect(find.text('Kaspi Gold'), findsOneWidget);
    await openTab(tester, AppStrings.tabExpenses);
    expect(find.text('Түскі ас'), findsOneWidget);
  });

  testWidgets('an expense needs a positive amount', (tester) async {
    final store = await createStore();
    await pumpApp(tester, store);

    await tester.tap(find.text(AppStrings.addCard));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, AppStrings.cardName),
      'Halyk',
    );
    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();

    await openTab(tester, AppStrings.tabExpenses);
    await tester.tap(find.text(AppStrings.addExpense));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, AppStrings.amount),
      '0',
    );
    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.invalidAmount), findsOneWidget);
    expect(find.text(AppStrings.addExpense), findsOneWidget);
  });

  testWidgets('adding an expense without a card sends you to add a card', (
    tester,
  ) async {
    await pumpApp(tester, await createStore());

    await openTab(tester, AppStrings.tabExpenses);
    await tester.tap(find.text(AppStrings.addExpense));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.addCardFirst), findsOneWidget);
    expect(find.widgetWithText(TextFormField, AppStrings.cardName), findsOne);
  });
}
