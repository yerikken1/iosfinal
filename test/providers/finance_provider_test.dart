import 'package:flutter_test/flutter_test.dart';
import 'package:pocket/core/constants/app_constants.dart';
import 'package:pocket/data/models/bank_card.dart';
import 'package:pocket/data/models/default_categories.dart';
import 'package:pocket/data/storage/local_store.dart';
import 'package:pocket/providers/finance_provider.dart';

import '../support/fixtures.dart';

void main() {
  late LocalStore store;
  late FinanceProvider finance;

  setUp(() async {
    store = await createStore();
    finance = FinanceProvider(store);
  });

  test('starts with no cards and the six default categories', () {
    expect(finance.cards, isEmpty);
    expect(finance.expenses, isEmpty);
    expect(finance.categories.length, 6);
  });

  test('every card and expense gets its own unique id', () {
    final example = SpecExample(finance);

    final ids = {
      example.kaspi.id,
      example.halyk.id,
      example.freedom.id,
      ...finance.expenses.map((e) => e.id),
    };
    expect(ids.length, 3 + finance.expenses.length);
  });

  test('every expense is linked to the card it was entered on', () {
    final example = SpecExample(finance);

    expect(finance.expensesForCard(example.kaspi.id).length, 3);
    expect(finance.expensesForCard(example.halyk.id).length, 3);
    expect(finance.expensesForCard(example.freedom.id).length, 2);
  });

  test('changes notify listeners', () {
    var notifications = 0;
    finance.addListener(() => notifications++);

    final card = finance.addCard(
      cardName: 'Kaspi Gold',
      bankName: '',
      colorValue: 0xFF000000,
      currency: 'KZT',
    );
    final expense = finance.addExpense(
      cardId: card.id,
      categoryId: DefaultCategories.food,
      amount: 100,
      description: 'Lunch',
      date: DateTime(2026, 10),
      notes: '',
    );
    finance.updateExpense(expense.copyWith(amount: 200));
    finance.deleteExpense(expense.id);

    expect(notifications, 4);
  });

  group('editing an expense', () {
    test('can change the card, category and amount', () {
      final example = SpecExample(finance);
      final expense = finance.expensesForCard(example.kaspi.id).first;

      finance.updateExpense(
        expense.copyWith(
          cardId: example.halyk.id,
          categoryId: DefaultCategories.travel,
          amount: 999,
        ),
      );

      expect(finance.expensesForCard(example.kaspi.id).length, 2);
      final moved = finance
          .expensesForCard(example.halyk.id)
          .firstWhere((e) => e.id == expense.id);
      expect(moved.categoryId, DefaultCategories.travel);
      expect(moved.amount, 999);
    });

    test('deleting removes only that expense', () {
      final example = SpecExample(finance);
      final expense = finance.expensesForCard(example.kaspi.id).first;

      finance.deleteExpense(expense.id);

      expect(finance.expenses.length, 7);
      expect(finance.expenses.any((e) => e.id == expense.id), isFalse);
    });
  });

  group('deleting a card', () {
    test('removes its expenses and leaves other cards untouched', () {
      final example = SpecExample(finance);

      finance.deleteCard(example.kaspi.id);

      expect(finance.cardById(example.kaspi.id), isNull);
      expect(finance.cards.length, 2);
      expect(finance.expenses.length, 5);
      expect(
        finance.expenses.every((e) => e.cardId != example.kaspi.id),
        isTrue,
      );
    });

    test('can move its expenses to another card instead', () {
      final example = SpecExample(finance);

      finance.deleteCard(example.kaspi.id, moveToCardId: example.halyk.id);

      expect(finance.expenses.length, 8);
      expect(finance.expensesForCard(example.halyk.id).length, 6);
    });
  });

  group('categories', () {
    test('a new category is available to every card', () {
      final category = finance.addCategory(
        name: 'Денсаулық',
        colorValue: 0xFF123456,
        iconKey: 'health',
      );

      expect(finance.categoryById(category.id)?.name, 'Денсаулық');
      expect(finance.categories.length, 7);
    });

    test('a category in use cannot be deleted, an unused one can', () {
      final example = SpecExample(finance);
      final unused = finance.addCategory(
        name: 'Тест',
        colorValue: 0xFF123456,
        iconKey: 'gift',
      );

      expect(finance.deleteCategory(DefaultCategories.food), isFalse);
      expect(finance.categoryById(DefaultCategories.food), isNotNull);
      expect(finance.deleteCategory(unused.id), isTrue);
      expect(finance.categoryById(unused.id), isNull);
      expect(example.finance.expenses, isNotEmpty);
    });
  });

  test('totalsByCurrency keeps currencies apart', () {
    final kzt = finance.addCard(
      cardName: 'A',
      bankName: '',
      colorValue: 0,
      currency: 'KZT',
    );
    final usd = finance.addCard(
      cardName: 'B',
      bankName: '',
      colorValue: 0,
      currency: 'USD',
    );
    for (final (card, amount) in [(kzt, 5000.0), (usd, 40.0), (kzt, 1000.0)]) {
      finance.addExpense(
        cardId: card.id,
        categoryId: DefaultCategories.food,
        amount: amount,
        description: 'x',
        date: DateTime(2026, 10),
        notes: '',
      );
    }

    expect(finance.totalsByCurrency(finance.expenses), {
      'KZT': 6000,
      'USD': 40,
    });
  });

  group('persistence', () {
    test('cards, expenses and categories survive a restart', () async {
      final example = SpecExample(finance);
      final custom = finance.addCategory(
        name: 'Денсаулық',
        colorValue: 0xFF123456,
        iconKey: 'health',
      );
      finance.updateCard(example.halyk.copyWith(cardName: 'Halyk Bank'));

      final restored = FinanceProvider(await reopenStore());

      expect(restored.cards.map((c) => c.cardName), [
        'Kaspi Gold',
        'Halyk Bank',
        'Freedom',
      ]);
      expect(restored.cards.first.bankName, 'Kaspi');
      expect(restored.cards.first.currency, 'KZT');
      expect(restored.expenses.length, 8);
      expect(restored.categoryById(custom.id)?.iconKey, 'health');
      expect(
        restored.expensesForCard(example.freedom.id).map((e) => e.amount),
        unorderedEquals([40000, 4000]),
      );
    });

    test('default categories are only created on the first launch', () async {
      finance.deleteCategory(DefaultCategories.travel);

      final restored = FinanceProvider(await reopenStore());

      expect(restored.categories.length, 5);
      expect(restored.categoryById(DefaultCategories.travel), isNull);
    });

    test('unreadable saved data falls back to empty lists', () async {
      final broken = await createStore({
        'cards': 'not json',
        'expenses': '{"oops": 1}',
      });

      final restored = FinanceProvider(broken);

      expect(restored.cards, isEmpty);
      expect(restored.expenses, isEmpty);
    });
  });

  test('totalsByCurrency sums amounts in whole cents', () {
    final card = finance.addCard(
      cardName: 'Cents',
      bankName: '',
      colorValue: 0xFFE53935,
      currency: 'KZT',
    );
    for (var i = 0; i < 10; i++) {
      finance.addExpense(
        cardId: card.id,
        categoryId: DefaultCategories.food,
        amount: 0.1,
        description: 'tenth',
        date: DateTime(2026, 10, 5),
        notes: '',
      );
    }

    expect(finance.totalsByCurrency(finance.expenses), {'KZT': 1.0});
  });
  group('card currency', () {
    test('cannot change while the card has expenses', () {
      final example = SpecExample(finance);

      expect(finance.canChangeCurrency(example.kaspi.id), isFalse);
      final changed = finance.updateCard(
        example.kaspi.copyWith(currency: 'USD'),
      );

      expect(changed, isFalse);
      expect(finance.cardById(example.kaspi.id)!.currency, 'KZT');
    });

    test('other fields of a card with expenses can still be edited', () {
      final example = SpecExample(finance);

      final changed = finance.updateCard(
        example.kaspi.copyWith(cardName: 'Kaspi Red'),
      );

      expect(changed, isTrue);
      expect(finance.cardById(example.kaspi.id)!.cardName, 'Kaspi Red');
    });

    test('can change while the card has no expenses', () {
      final card = finance.addCard(
        cardName: 'Empty',
        bankName: '',
        colorValue: 0xFFE53935,
        currency: 'KZT',
      );

      expect(finance.canChangeCurrency(card.id), isTrue);
      expect(finance.updateCard(card.copyWith(currency: 'USD')), isTrue);
      expect(finance.cardById(card.id)!.currency, 'USD');
    });

    test('updating an unknown card changes nothing and returns false', () {
      final ghost = SpecExample(finance).kaspi.copyWith(cardName: 'x');
      finance.deleteCard(ghost.id);

      expect(finance.updateCard(ghost), isFalse);
    });
  });
  group('moving expenses when a card is deleted', () {
    late BankCard kzt;
    late BankCard usd;

    void addTo(BankCard card, double amount) {
      finance.addExpense(
        cardId: card.id,
        categoryId: DefaultCategories.food,
        amount: amount,
        description: 'x',
        date: DateTime(2026, 10, 5),
        notes: '',
      );
    }

    setUp(() {
      kzt = finance.addCard(
        cardName: 'Tenge',
        bankName: '',
        colorValue: 0xFFE53935,
        currency: 'KZT',
      );
      usd = finance.addCard(
        cardName: 'Dollar',
        bankName: '',
        colorValue: 0xFF1E88E5,
        currency: 'USD',
      );
    });

    List<double> amountsOn(BankCard card) =>
        finance.expensesForCard(card.id).map((e) => e.amount).toList()..sort();

    test('converts every amount by the rate when currencies differ', () {
      addTo(kzt, 1000);
      addTo(kzt, 250.5);

      finance.deleteCard(kzt.id, moveToCardId: usd.id, rate: 0.002);

      expect(finance.cardById(kzt.id), isNull);
      expect(amountsOn(usd), [0.5, 2]);
    });

    test('leaves amounts alone and needs no rate for the same currency', () {
      final other = finance.addCard(
        cardName: 'Tenge 2',
        bankName: '',
        colorValue: 0xFF43A047,
        currency: 'KZT',
      );
      addTo(kzt, 1000);

      finance.deleteCard(kzt.id, moveToCardId: other.id);

      expect(amountsOn(other), [1000]);
    });

    test('a different currency without a rate throws and changes nothing', () {
      addTo(kzt, 1000);

      expect(
        () => finance.deleteCard(kzt.id, moveToCardId: usd.id),
        throwsArgumentError,
      );
      expect(
        () => finance.deleteCard(kzt.id, moveToCardId: usd.id, rate: 0),
        throwsArgumentError,
      );
      expect(finance.cardById(kzt.id), isNotNull);
      expect(amountsOn(kzt), [1000]);
      expect(amountsOn(usd), isEmpty);
    });

    test('a rate that makes an amount zero or too large changes nothing', () {
      addTo(kzt, 1);
      addTo(kzt, AppConstants.maxAmount);

      expect(finance.isConversionValid(kzt.id, 0.0001), isFalse);
      expect(finance.isConversionValid(kzt.id, 2), isFalse);
      expect(
        () => finance.deleteCard(kzt.id, moveToCardId: usd.id, rate: 2),
        throwsArgumentError,
      );
      expect(finance.cardById(kzt.id), isNotNull);
      expect(amountsOn(kzt), [1, AppConstants.maxAmount]);
    });

    test('moving to a card that does not exist throws and changes nothing', () {
      addTo(kzt, 1000);

      expect(
        () => finance.deleteCard(kzt.id, moveToCardId: 'missing'),
        throwsArgumentError,
      );
      expect(amountsOn(kzt), [1000]);
    });
  });

  test('expenses on one date are listed newest-created first, also after a '
      'restart', () async {
    final card = finance.addCard(
      cardName: 'Order',
      bankName: '',
      colorValue: 0xFFE53935,
      currency: 'KZT',
    );
    for (final name in ['a', 'b', 'c']) {
      finance.addExpense(
        cardId: card.id,
        categoryId: DefaultCategories.food,
        amount: 1,
        description: name,
        date: DateTime(2026, 10, 5),
        notes: '',
      );
    }

    expect(finance.expenses.map((e) => e.description), ['c', 'b', 'a']);

    final restored = FinanceProvider(await reopenStore());
    expect(restored.expenses.map((e) => e.description), ['c', 'b', 'a']);
  });
}
