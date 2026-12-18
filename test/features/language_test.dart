import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket/core/constants/app_constants.dart';
import 'package:pocket/core/constants/app_strings.dart';
import 'package:pocket/models/app_language.dart';
import 'package:pocket/models/default_categories.dart';
import 'package:pocket/providers/finance_provider.dart';
import 'package:pocket/screens/expenses/expense_form_screen.dart';
import 'package:pocket/services/local_store.dart';

import '../support/fixtures.dart';
import '../support/pump_app.dart';

/// A card with one expense saved the old way (the Kazakh category name as its
/// description) and one with no description.
Future<LocalStore> storeWithExpenses() async {
  final store = await createStore();
  final finance = FinanceProvider(store);
  final card = finance.addCard(
    cardName: 'Kaspi Gold',
    bankName: 'Kaspi',
    colorValue: 0xFFD7142F,
    currency: 'KZT',
  );
  for (final (category, description) in [
    (DefaultCategories.food, 'Тамақ'),
    (DefaultCategories.travel, ''),
  ]) {
    finance.addExpense(
      cardId: card.id,
      categoryId: category,
      amount: 100,
      description: description,
      date: DateTime.now(),
      notes: '',
    );
  }
  return store;
}

Future<void> choose(WidgetTester tester, AppLanguage language) async {
  await openTab(tester, AppStrings.tabSettings);
  await tester.tap(find.text(language.label));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('switching the language retranslates the app at once', (
    tester,
  ) async {
    await pumpApp(tester, await storeWithExpenses());

    await choose(tester, AppLanguage.ru);
    expect(find.text('Настройки'), findsWidgets);
    expect(find.text('Еда'), findsOneWidget);

    await openTab(tester, 'Операции');
    // Both saved expenses show their category in Russian.
    expect(find.text('Еда'), findsOneWidget);
    expect(find.text('Путешествия'), findsOneWidget);
    expect(find.textContaining('Тамақ'), findsNothing);

    await choose(tester, AppLanguage.en);
    await openTab(tester, 'Transactions');
    expect(find.text('Food'), findsOneWidget);
    expect(find.text('Travel'), findsOneWidget);
  });

  testWidgets('the language survives a restart', (tester) async {
    await pumpApp(tester, await storeWithExpenses());
    await choose(tester, AppLanguage.ru);

    // A real restart: nothing in memory, only what was saved.
    await tester.pumpWidget(const SizedBox());
    AppStrings.language = AppLanguage.kk;
    await pumpApp(tester, await reopenStore());

    expect(find.text('Карты'), findsWidgets);
    expect(find.text('Карталар'), findsNothing);
  });

  testWidgets('search finds an expense by its translated title', (
    tester,
  ) async {
    await pumpApp(tester, await storeWithExpenses());
    await choose(tester, AppLanguage.en);
    await openTab(tester, 'Transactions');

    await tester.enterText(find.byType(TextField).first, 'trav');
    await tester.pumpAndSettle(const Duration(milliseconds: 400));

    expect(find.text('Travel'), findsOneWidget);
    expect(find.text('Food'), findsNothing);
  });

  testWidgets('Material dialogs follow the language', (tester) async {
    await pumpApp(tester, await storeWithExpenses());
    await choose(tester, AppLanguage.ru);
    await openTab(tester, 'Операции');
    await tester.tap(find.text('Добавить расход'));
    await tester.pumpAndSettle();
    expect(find.byType(ExpenseFormScreen), findsOneWidget);

    await tester.tap(find.text(AppStrings.date));
    await tester.pumpAndSettle();

    expect(find.text('Отмена'), findsOneWidget);
  });

  for (final language in AppLanguage.values) {
    testWidgets('both date pickers open in ${language.name}', (tester) async {
      // Wider than a phone: the square glyphs of the test font do not fit the
      // range picker's own header, while the real font does even at 320 px.
      await pumpApp(
        tester,
        await storeWithExpenses(),
        size: const Size(600, 1000),
      );
      await choose(tester, language);
      await openTab(tester, AppStrings.tabOperations);

      // The range picker behind the date filter chip.
      await tester.ensureVisible(find.text(AppStrings.anyDate));
      await tester.tap(find.text(AppStrings.anyDate));
      await tester.pumpAndSettle();
      expect(find.byType(DateRangePickerDialog), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(CloseButton));
      await tester.pumpAndSettle();

      // The single date picker in the expense form.
      await tester.tap(find.text(AppStrings.addExpense));
      await tester.pumpAndSettle();
      await tester.tap(find.text(AppStrings.date));
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final language in [AppLanguage.ru, AppLanguage.en]) {
    testWidgets('${language.name} fits a narrow phone with large text', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(tester, await storeWithExpenses());
      await choose(tester, language);
      expect(tester.takeException(), isNull, reason: 'settings');

      await openTab(tester, AppStrings.tabCards);
      expect(tester.takeException(), isNull, reason: 'cards');
      await tester.tap(find.text('Kaspi Gold').first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'card detail');
    });
  }

  test('Russian dates change the month ending, headings do not', () {
    AppStrings.language = AppLanguage.ru;
    addTearDown(() => AppStrings.language = AppLanguage.kk);

    expect(AppStrings.monthNameInDate(12), 'декабря');
    expect(AppStrings.monthName(12), 'декабрь');
    expect(AppConstants.appName, 'Pocket');
  });
}
