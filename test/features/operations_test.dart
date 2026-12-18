import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket/core/constants/app_strings.dart';
import 'package:pocket/core/utils/formatters.dart';
import 'package:pocket/models/default_categories.dart';
import 'package:pocket/models/entry_kind.dart';
import 'package:pocket/providers/finance_provider.dart';
import 'package:pocket/services/local_store.dart';

import '../support/fixtures.dart';
import '../support/pump_app.dart';

/// 12 000 ₸ spent and 300 000 ₸ received this month.
Future<LocalStore> monthStore() async {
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
      amount: kind == EntryKind.income ? 300000 : 12000,
      description: '',
      date: DateTime.now(),
      notes: '',
      kind: kind,
    );
  }
  return store;
}

void main() {
  testWidgets('the month summary shows spending and income apart', (
    tester,
  ) async {
    await pumpApp(tester, await monthStore());

    expect(find.text(AppStrings.tabExpenses), findsOneWidget);
    expect(find.text(AppStrings.tabIncomes), findsOneWidget);
    expect(find.text(formatMoney(-12000)), findsOneWidget);
    expect(find.text('+${formatMoney(300000)}'), findsOneWidget);
    expect(find.byType(VerticalDivider), findsOneWidget);
    // As tall as the columns, with no empty space under them.
    final height = tester.getSize(find.byType(VerticalDivider)).height;
    expect(height, inInclusiveRange(20, 80));
  });

  testWidgets('the section is called Operations and spending has a minus', (
    tester,
  ) async {
    await pumpApp(tester, await monthStore());
    await openTab(tester, AppStrings.tabOperations);

    expect(
      find.widgetWithText(AppBar, AppStrings.tabOperations),
      findsOneWidget,
    );
    // The row and the total under the filters.
    expect(find.text(formatMoney(-12000)), findsNWidgets(2));

    await tester.tap(find.text(AppStrings.tabIncomes));
    await tester.pumpAndSettle();
    expect(find.text('+${formatMoney(300000)}'), findsNWidgets(2));
  });
}
