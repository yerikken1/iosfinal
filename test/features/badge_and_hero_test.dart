import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket/core/constants/app_strings.dart';
import 'package:pocket/models/default_categories.dart';
import 'package:pocket/providers/finance_provider.dart';
import 'package:pocket/screens/cards/card_detail_screen.dart';
import 'package:provider/provider.dart';

import '../support/fixtures.dart';
import '../support/pump_app.dart';

void main() {
  Finder badgeWith(String count) =>
      find.descendant(of: find.byType(Badge), matching: find.text(count));

  testWidgets('the expenses badge is hidden while there are no expenses', (
    tester,
  ) async {
    await pumpApp(tester, await createStore());

    expect(badgeWith('0'), findsNothing);
  });

  testWidgets('a change on the detail screen updates the badge right away', (
    tester,
  ) async {
    final store = await createStore();
    FinanceProvider(store).addCard(
      cardName: 'Kaspi Gold',
      bankName: 'Kaspi',
      colorValue: 0xFFE53935,
      currency: 'KZT',
    );
    await pumpApp(tester, store);

    await tester.tap(find.text('Kaspi Gold').first);
    await tester.pumpAndSettle();
    final finance = tester
        .element(find.byType(CardDetailScreen))
        .read<FinanceProvider>();
    final expense = finance.addExpense(
      cardId: finance.cards.single.id,
      categoryId: DefaultCategories.food,
      amount: 100,
      description: 'Түскі ас',
      date: DateTime.now(),
      notes: '',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(badgeWith('1'), findsWidgets);

    finance.deleteExpense(expense.id);
    await tester.pumpAndSettle();
    expect(badgeWith('1'), findsNothing);
  });

  testWidgets('the badge counts the expenses of every card', (tester) async {
    final store = await createStore();
    SpecExample(FinanceProvider(store));
    await pumpApp(tester, store);
    await openTab(tester, AppStrings.tabSettings);

    expect(badgeWith('8'), findsWidgets);
  });

  testWidgets('the bank card flies from the list to the detail screen', (
    tester,
  ) async {
    final store = await createStore();
    final card = FinanceProvider(store).addCard(
      cardName: 'Kaspi Gold',
      bankName: 'Kaspi',
      colorValue: 0xFFE53935,
      currency: 'KZT',
    );
    await pumpApp(tester, store);
    Finder hero() => find.byWidgetPredicate(
      (w) => w is Hero && w.tag == 'bank-card-${card.id}',
      skipOffstage: false,
    );

    expect(hero(), findsOneWidget);

    await tester.tap(find.text('Kaspi Gold').first);
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: find.byType(CardDetailScreen), matching: hero()),
      findsOneWidget,
    );
  });
}
