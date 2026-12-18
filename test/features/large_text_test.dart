import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket/core/constants/app_strings.dart';
import 'package:pocket/models/app_language.dart';
import 'package:pocket/providers/finance_provider.dart';

import '../support/fixtures.dart';
import '../support/pump_app.dart';

void main() {
  for (final language in AppLanguage.values) {
    testWidgets(
      'new controls fit a small phone, large text, ${language.name}',
      (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 1.6;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final store = await createStore();
        await store.saveLanguage(language);
        // A ruble card gives the widest currency switch: four choices.
        FinanceProvider(store).addCard(
          cardName: 'Kaspi Gold',
          bankName: 'Kaspi',
          colorValue: 0xFFE53935,
          currency: 'RUB',
        );
        await pumpApp(tester, store, size: const Size(320, 640));

        await openTab(tester, AppStrings.tabOperations);
        expect(tester.takeException(), isNull, reason: 'list');

        await tester.tap(find.text(AppStrings.tabIncomes));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'income list');

        await tester.tap(find.text(AppStrings.addIncome));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'form');
        tester.state<NavigatorState>(find.byType(Navigator).first).pop();
        await tester.pumpAndSettle();

        await openTab(tester, AppStrings.tabStatistics);
        expect(tester.takeException(), isNull, reason: 'statistics');
        await openTab(tester, AppStrings.tabSettings);
        expect(tester.takeException(), isNull, reason: 'settings');
      },
    );
  }
}
