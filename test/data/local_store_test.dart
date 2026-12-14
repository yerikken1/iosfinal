import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pocket/data/models/bank_card.dart';
import 'package:pocket/data/models/expense.dart';

import '../support/fixtures.dart';

void main() {
  Map<String, dynamic> expenseJson(String id) => Expense(
    id: id,
    cardId: 'card',
    categoryId: 'food',
    amount: 100,
    description: id,
    date: DateTime(2026, 10, 5),
  ).toJson();

  test('one malformed expense does not drop the valid ones', () async {
    final broken = expenseJson('broken')..remove('amount');
    final store = await createStore({
      'expenses': jsonEncode([
        expenseJson('a'),
        broken,
        expenseJson('b'),
        'not even an object',
        expenseJson('c'),
      ]),
    });

    expect(store.loadExpenses().map((e) => e.id), ['a', 'b', 'c']);
  });

  test('one malformed card does not drop the valid ones', () async {
    final good = BankCard(
      id: 'k',
      cardName: 'Kaspi',
      colorValue: 0xFFE53935,
      currency: 'KZT',
      createdAt: DateTime(2026, 10, 1),
    );
    final store = await createStore({
      'cards': jsonEncode([
        {'id': 'half'},
        good.toJson(),
      ]),
    });

    expect(store.loadCards().map((c) => c.id), ['k']);
  });

  test('text that is not a JSON list still loads as nothing', () async {
    final store = await createStore({
      'expenses': '{"oops": 1}',
      'cards': 'not json',
      'categories': '42',
    });

    expect(store.loadExpenses(), isEmpty);
    expect(store.loadCards(), isEmpty);
    expect(store.loadCategories(), isNull);
  });

  test('expenses with an impossible amount are skipped, not loaded', () async {
    Map<String, dynamic> withAmount(String id, Object amount) =>
        expenseJson(id)..['amount'] = amount;
    final store = await createStore({
      'expenses': jsonEncode([
        expenseJson('ok'),
        withAmount('huge', 1e308),
        withAmount('over', 1000000000000.0),
        withAmount('zero', 0),
        withAmount('negative', -5),
      ]),
    });

    expect(store.loadExpenses().map((e) => e.id), ['ok']);
  });
}
