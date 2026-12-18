import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket/core/constants/app_strings.dart';
import 'package:pocket/core/utils/formatters.dart';
import 'package:pocket/models/default_categories.dart';
import 'package:pocket/providers/finance_provider.dart';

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
    await openTab(tester, AppStrings.tabExpenses);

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
    expect(find.text(shown), findsOneWidget);
    await tester.tap(find.text(AppStrings.tabExpenses).first);
    await tester.pumpAndSettle();
    expect(find.text(shown), findsNothing);

    final restored = FinanceProvider(await reopenStore());
    expect(restored.incomes.single.categoryId, DefaultCategories.salary);
    expect(restored.currencyOf(restored.incomes.single), 'USD');
    expect(restored.expenses, isEmpty);
  });
}
