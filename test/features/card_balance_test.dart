import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pocket/core/utils/formatters.dart';
import 'package:pocket/models/default_categories.dart';
import 'package:pocket/models/entry_kind.dart';
import 'package:pocket/providers/finance_provider.dart';
import 'package:pocket/services/local_store.dart';

import '../support/fixtures.dart';
import '../support/pump_app.dart';

/// A tenge card with 300 000 ₸ and 200 $ of income and 50 € of spending.
Future<LocalStore> multiCurrencyStore({double scale = 1}) async {
  final store = await createStore();
  final finance = FinanceProvider(store);
  final card = finance.addCard(
    cardName: 'Kaspi Gold',
    bankName: 'Kaspi',
    colorValue: 0xFFE53935,
    currency: 'KZT',
  );
  void add(double amount, String currency, EntryKind kind) {
    finance.addExpense(
      cardId: card.id,
      categoryId: kind == EntryKind.income
          ? DefaultCategories.salary
          : DefaultCategories.food,
      amount: amount * scale,
      description: '',
      date: DateTime.now(),
      notes: '',
      kind: kind,
      currency: currency,
    );
  }

  add(300000, 'KZT', EntryKind.income);
  add(200, 'USD', EntryKind.income);
  add(50, 'EUR', EntryKind.expense);
  return store;
}

final http.Client offline = MockClient(
  (_) async => throw http.ClientException('offline'),
);

String usd(double amount) => formatMoney(amount, currency: 'USD');
String eur(double amount) => formatMoney(amount, currency: 'EUR');

void main() {
  testWidgets('the card shows its balance in three currencies', (tester) async {
    await pumpApp(tester, await multiCurrencyStore());

    expect(find.text(formatMoney(366000)), findsOneWidget);
    expect(find.text('≈ ${usd(762.5)} · ${eur(610)}'), findsOneWidget);

    await tester.tap(find.text('Kaspi Gold'));
    await tester.pumpAndSettle();

    // Balance, then income, then spending.
    for (final amount in [
      usd(762.5),
      eur(610),
      formatMoney(396000),
      usd(825),
      eur(660),
      formatMoney(30000),
      usd(62.5),
      eur(50),
    ]) {
      expect(find.text(amount), findsWidgets, reason: amount);
    }
    final entered = find.text(
      formatTotals({'KZT': 300000, 'USD': 200, 'EUR': -50}),
    );
    await tester.scrollUntilVisible(entered, 200);
    expect(entered, findsOneWidget);
  });

  testWidgets('without any rate the converted balance is a dash', (
    tester,
  ) async {
    await pumpApp(tester, await multiCurrencyStore(), client: offline);

    expect(find.text('—'), findsOneWidget);
    expect(
      find.text(formatTotals({'KZT': 300000, 'USD': 200, 'EUR': -50})),
      findsOneWidget,
    );
  });

  testWidgets('large amounts and large text fit a small screen', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpApp(
      tester,
      await multiCurrencyStore(scale: 1000000),
      size: const Size(320, 640),
    );
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(find.text('Kaspi Gold'), 100);
    await tester.ensureVisible(find.text('Kaspi Gold'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kaspi Gold'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // Down to the end, so that everything gets laid out.
    for (var i = 0; i < 8; i++) {
      await tester.drag(find.byType(ListView).last, const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
