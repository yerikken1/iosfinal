import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket/core/constants/app_strings.dart';
import 'package:pocket/core/utils/formatters.dart';
import 'package:pocket/models/bank_card.dart';
import 'package:pocket/models/default_categories.dart';
import 'package:pocket/models/expense.dart';
import 'package:pocket/providers/finance_provider.dart';
import 'package:pocket/widgets/statistics/category_selection_list.dart';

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

    await openTab(tester, AppStrings.tabOperations);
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
    await openTab(tester, AppStrings.tabOperations);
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

    await openTab(tester, AppStrings.tabOperations);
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

    await openTab(tester, AppStrings.tabOperations);
    await tester.tap(find.text(AppStrings.addExpense));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.addCardFirst), findsOneWidget);
    expect(find.widgetWithText(TextFormField, AppStrings.cardName), findsOne);
  });

  Future<void> openCardEditor(
    WidgetTester tester, {
    required bool withExpense,
  }) async {
    final store = await createStore();
    final finance = FinanceProvider(store);
    final card = finance.addCard(
      cardName: 'Kaspi Gold',
      bankName: '',
      colorValue: 0xFFE53935,
      currency: 'KZT',
    );
    if (withExpense) {
      finance.addExpense(
        cardId: card.id,
        categoryId: DefaultCategories.food,
        amount: 500,
        description: 'Lunch',
        date: DateTime(2026, 10, 5),
        notes: '',
      );
    }

    await pumpApp(tester, await reopenStore());
    await openTab(tester, AppStrings.tabCards);
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.edit));
    await tester.pumpAndSettle();
  }

  testWidgets('the currency of a card with expenses is locked', (tester) async {
    await openCardEditor(tester, withExpense: true);

    final dropdown = tester.widget<DropdownButtonFormField<String>>(
      find.byType(DropdownButtonFormField<String>),
    );
    expect(dropdown.onChanged, isNull);
    expect(find.text(AppStrings.currencyLockedHint), findsOneWidget);
  });

  testWidgets('the currency of a card without expenses can be changed', (
    tester,
  ) async {
    await openCardEditor(tester, withExpense: false);

    final dropdown = tester.widget<DropdownButtonFormField<String>>(
      find.byType(DropdownButtonFormField<String>),
    );
    expect(dropdown.onChanged, isNotNull);
    expect(find.text(AppStrings.currencyLockedHint), findsNothing);
  });

  Future<void> openMoveDialogToUsdCard(WidgetTester tester) async {
    final store = await createStore();
    final finance = FinanceProvider(store);
    final tenge = finance.addCard(
      cardName: 'Tenge',
      bankName: '',
      colorValue: 0xFFE53935,
      currency: 'KZT',
    );
    finance.addCard(
      cardName: 'Dollar',
      bankName: '',
      colorValue: 0xFF1E88E5,
      currency: 'USD',
    );
    finance.addExpense(
      cardId: tenge.id,
      categoryId: DefaultCategories.food,
      amount: 1000,
      description: 'Lunch',
      date: DateTime(2026, 10, 5),
      notes: '',
    );

    await pumpApp(tester, await reopenStore());
    await openTab(tester, AppStrings.tabCards);
    await tester.tap(find.byIcon(Icons.more_vert).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.delete));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.moveExpenses));
    await tester.pumpAndSettle();
  }

  Finder deleteButton() => find.widgetWithText(FilledButton, AppStrings.delete);

  testWidgets('moving to a card of another currency asks for a rate', (
    tester,
  ) async {
    await openMoveDialogToUsdCard(tester);

    final rateField = find.widgetWithText(
      TextField,
      AppStrings.rateLabel('KZT', 'USD'),
    );
    expect(rateField, findsOneWidget);
    expect(tester.widget<FilledButton>(deleteButton()).onPressed, isNull);

    await tester.enterText(rateField, 'abc');
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(deleteButton()).onPressed, isNull);

    await tester.enterText(rateField, '0,002');
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(deleteButton()).onPressed, isNotNull);
    expect(find.textContaining(formatMoney(2, currency: 'USD')), findsWidgets);

    await tester.tap(deleteButton());
    await tester.pumpAndSettle();

    expect(find.text('Tenge'), findsNothing);
    await openTab(tester, AppStrings.tabOperations);
    expect(find.text(formatMoney(-2, currency: 'USD')), findsWidgets);
  });

  testWidgets('cancelling the move leaves the card and its expenses', (
    tester,
  ) async {
    await openMoveDialogToUsdCard(tester);

    await tester.tap(find.text(AppStrings.cancel));
    await tester.pumpAndSettle();

    expect(find.text('Tenge'), findsOneWidget);
    expect(find.text('Dollar'), findsOneWidget);
    await openTab(tester, AppStrings.tabOperations);
    expect(find.text(formatMoney(-1000)), findsWidgets);
  });

  Future<DateTime> openExpenseEditor(
    WidgetTester tester, {
    required int daysFromToday,
  }) async {
    final store = await createStore();
    final finance = FinanceProvider(store);
    final card = finance.addCard(
      cardName: 'Kaspi Gold',
      bankName: '',
      colorValue: 0xFFE53935,
      currency: 'KZT',
    );
    final now = DateTime.now();
    final date = DateTime(now.year, now.month, now.day + daysFromToday);
    finance.addExpense(
      cardId: card.id,
      categoryId: DefaultCategories.food,
      amount: 500,
      description: 'Lunch',
      date: date,
      notes: '',
    );

    await pumpApp(tester, await reopenStore());
    await openTab(tester, AppStrings.tabOperations);
    await tester.tap(find.text('Lunch'));
    await tester.pumpAndSettle();
    return date;
  }

  testWidgets('the date picker never offers a day after today', (tester) async {
    await openExpenseEditor(tester, daysFromToday: 0);

    await tester.tap(find.byIcon(Icons.calendar_today));
    await tester.pumpAndSettle();

    final now = DateTime.now();
    final picker = tester.widget<CalendarDatePicker>(
      find.byType(CalendarDatePicker),
    );
    expect(picker.lastDate, DateTime(now.year, now.month, now.day));
  });

  testWidgets('an expense saved with a future date can still be edited', (
    tester,
  ) async {
    final tomorrow = await openExpenseEditor(tester, daysFromToday: 1);
    expect(find.text(formatDate(tomorrow)), findsOneWidget);

    await tester.tap(find.byIcon(Icons.calendar_today));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(CalendarDatePicker), findsOneWidget);
  });

  testWidgets('an expense with an unknown category is still listed and '
      'counted', (tester) async {
    final card = BankCard(
      id: 'k',
      cardName: 'Kaspi Gold',
      colorValue: 0xFFE53935,
      currency: 'KZT',
      createdAt: DateTime(2026, 10, 1),
    );
    final orphan = Expense(
      id: 'e',
      cardId: 'k',
      categoryId: 'deleted-category',
      amount: 777,
      description: 'Mystery',
      date: DateTime(2026, 10, 5),
    );
    final store = await createStore({
      'cards': jsonEncode([card.toJson()]),
      'expenses': jsonEncode([orphan.toJson()]),
    });

    await pumpApp(tester, store);
    await openTab(tester, AppStrings.tabOperations);

    expect(find.text('Mystery'), findsOneWidget);
    expect(find.textContaining(AppStrings.uncategorized), findsOneWidget);
    expect(find.text(formatMoney(-777)), findsNWidgets(2));
  });

  testWidgets('the amount field shows the symbol of the chosen card', (
    tester,
  ) async {
    final store = await createStore();
    final finance = FinanceProvider(store);
    finance.addCard(
      cardName: 'Tenge',
      bankName: '',
      colorValue: 0xFFE53935,
      currency: 'KZT',
    );
    finance.addCard(
      cardName: 'Dollar',
      bankName: '',
      colorValue: 0xFF1E88E5,
      currency: 'USD',
    );

    await pumpApp(tester, await reopenStore());
    await openTab(tester, AppStrings.tabOperations);
    await tester.tap(find.text(AppStrings.addExpense));
    await tester.pumpAndSettle();

    expect(find.text('₸'), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dollar · USD').last);
    await tester.pumpAndSettle();

    expect(find.text('₸'), findsNothing);
    expect(find.text(r'$'), findsOneWidget);
  });

  testWidgets('an expense with an unknown category can be opened for editing', (
    tester,
  ) async {
    final card = BankCard(
      id: 'k',
      cardName: 'Kaspi Gold',
      colorValue: 0xFFE53935,
      currency: 'KZT',
      createdAt: DateTime(2026, 10, 1),
    );
    final orphan = Expense(
      id: 'e',
      cardId: 'k',
      categoryId: 'deleted-category',
      amount: 777,
      description: 'Mystery',
      date: DateTime(2026, 10, 5),
    );
    final store = await createStore({
      'cards': jsonEncode([card.toJson()]),
      'expenses': jsonEncode([orphan.toJson()]),
    });

    await pumpApp(tester, store);
    await openTab(tester, AppStrings.tabOperations);
    await tester.tap(find.text('Mystery'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text(AppStrings.editExpense), findsOneWidget);
  });

  testWidgets('an expense on an unknown card shows no wrong currency', (
    tester,
  ) async {
    final orphan = Expense(
      id: 'e',
      cardId: 'gone-card',
      categoryId: DefaultCategories.food,
      amount: 777,
      description: 'Mystery',
      date: DateTime(2026, 10, 5),
    );
    final store = await createStore({
      'expenses': jsonEncode([orphan.toJson()]),
    });

    await pumpApp(tester, store);
    await openTab(tester, AppStrings.tabOperations);

    expect(find.text(formatMoney(-777, currency: '?')), findsOneWidget);
    expect(find.text(formatMoney(-777)), findsNothing);
  });
}
