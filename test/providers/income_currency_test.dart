import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pocket/models/bank_card.dart';
import 'package:pocket/models/default_categories.dart';
import 'package:pocket/models/entry_kind.dart';
import 'package:pocket/models/expense.dart';
import 'package:pocket/providers/finance_provider.dart';

import '../support/fixtures.dart';

void main() {
  late FinanceProvider finance;
  late BankCard card;

  setUp(() async {
    finance = FinanceProvider(await createStore());
    card = finance.addCard(
      cardName: 'Kaspi',
      bankName: '',
      colorValue: 0xFFE53935,
      currency: 'KZT',
    );
  });

  Expense add(
    double amount, {
    EntryKind kind = EntryKind.expense,
    String? currency,
    String? categoryId,
  }) {
    return finance.addExpense(
      cardId: card.id,
      categoryId:
          categoryId ??
          (kind == EntryKind.income
              ? DefaultCategories.salary
              : DefaultCategories.food),
      amount: amount,
      description: '',
      date: DateTime(2026, 10, 5),
      notes: '',
      kind: kind,
      currency: currency,
    );
  }

  test('income stays out of the expenses and in the card records', () {
    add(100);
    add(500, kind: EntryKind.income);

    expect(finance.expenses.map((e) => e.amount), [100]);
    expect(finance.incomes.map((e) => e.amount), [500]);
    expect(finance.entries.length, 2);
    expect(finance.expensesForCard(card.id).length, 1);
    expect(finance.entriesForCard(card.id).length, 2);
    expect(finance.canChangeCurrency(card.id), isFalse);
  });

  test('a record has its own currency, or the card\'s when none is given', () {
    final own = add(5, currency: 'USD');
    final cards = add(7);

    expect(finance.currencyOf(own), 'USD');
    expect(finance.currencyOf(cards), 'KZT');
    expect(finance.totalsByCurrency(finance.expenses), {'USD': 5, 'KZT': 7});
  });

  test('kind and currency survive a restart', () async {
    add(200, kind: EntryKind.income, currency: 'EUR');

    final restored = FinanceProvider(await reopenStore());

    final income = restored.incomes.single;
    expect(restored.currencyOf(income), 'EUR');
    expect(restored.expenses, isEmpty);
  });

  test('income has its own categories', () {
    expect(finance.categories.length, 6);
    expect(finance.incomeCategories.map((c) => c.id), [
      DefaultCategories.salary,
      DefaultCategories.scholarship,
      DefaultCategories.transfer,
      DefaultCategories.gift,
      DefaultCategories.otherIncome,
    ]);
    expect(finance.categoryById(DefaultCategories.salary), isNotNull);

    final own = finance.addCategory(
      name: 'Фриланс',
      colorValue: 0xFF000000,
      iconKey: 'category',
      kind: EntryKind.income,
    );
    expect(finance.incomeCategories.last.id, own.id);
    expect(finance.categories.length, 6);
  });

  test('data saved before income existed loads unchanged', () async {
    final oldCategory = DefaultCategories.create().first.toJson()
      ..remove('kind');
    final store = await createStore({
      'cards': jsonEncode([card.toJson()]),
      'categories': jsonEncode([oldCategory]),
      'expenses': jsonEncode([
        {
          'id': '1-1',
          'cardId': card.id,
          'categoryId': DefaultCategories.food,
          'amount': 1500,
          'description': 'x',
          'date': '2026-10-05T00:00:00.000',
        },
      ]),
    });

    final restored = FinanceProvider(store);

    final old = restored.expenses.single;
    expect(old.kind, EntryKind.expense);
    expect(old.amount, 1500);
    expect(restored.currencyOf(old), 'KZT');
    expect(restored.categories.map((c) => c.id), [DefaultCategories.food]);
    expect(restored.incomeCategories.length, 5);
  });

  test('moving records converts only the card\'s own currency', () {
    final dollarCard = finance.addCard(
      cardName: 'USD',
      bankName: '',
      colorValue: 0xFF000000,
      currency: 'USD',
    );
    final tenge = add(4800);
    final euro = add(10, currency: 'EUR', kind: EntryKind.income);

    finance.deleteCard(card.id, moveToCardId: dollarCard.id, rate: 0.002);

    final moved = {for (final e in finance.entries) e.id: e};
    expect(moved[tenge.id]!.amount, 9.6);
    expect(finance.currencyOf(moved[tenge.id]!), 'USD');
    expect(moved[euro.id]!.amount, 10);
    expect(finance.currencyOf(moved[euro.id]!), 'EUR');
  });

  test('no rate is needed when nothing is in the card\'s currency', () {
    final dollarCard = finance.addCard(
      cardName: 'USD',
      bankName: '',
      colorValue: 0xFF000000,
      currency: 'USD',
    );
    add(10, currency: 'EUR');

    finance.deleteCard(card.id, moveToCardId: dollarCard.id);

    expect(finance.currencyOf(finance.expenses.single), 'EUR');
  });
}
