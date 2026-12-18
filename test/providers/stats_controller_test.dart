import 'package:flutter_test/flutter_test.dart';
import 'package:pocket/models/default_categories.dart';
import 'package:pocket/models/entry_kind.dart';
import 'package:pocket/providers/finance_provider.dart';
import 'package:pocket/providers/stats_controller.dart';
import 'package:pocket/services/currency_converter.dart';
import 'package:pocket/services/local_store.dart';

import '../support/fixtures.dart';

void main() {
  late LocalStore store;
  late FinanceProvider finance;
  late SpecExample example;
  late StatsController stats;

  final now = DateTime(2026, 10, 20);

  setUp(() async {
    store = await createStore();
    finance = FinanceProvider(store);
    example = SpecExample(finance);
    stats = StatsController(store, now: now);
  });

  test('starts on the current month with all cards', () {
    expect(stats.month, DateTime(2026, 10));
    expect(stats.cardFilter(finance), isNull);
    expect(stats.summary(finance).fullTotal, 97500);
  });

  group('month', () {
    test('moves back and forth but never past the current month', () {
      expect(stats.canGoForward, isFalse);
      stats.nextMonth();
      expect(stats.month, DateTime(2026, 10));

      stats
        ..previousMonth()
        ..previousMonth();
      expect(stats.month, DateTime(2026, 8));
      expect(stats.canGoForward, isTrue);
      expect(stats.summary(finance).isEmpty, isTrue);

      stats.nextMonth();
      expect(stats.month, DateTime(2026, 9));
    });

    test('goes back across the new year', () {
      final january = StatsController(store, now: DateTime(2026, 1, 5))
        ..previousMonth();

      expect(january.month, DateTime(2025, 12));
    });
  });

  group('card filter', () {
    test('limits the numbers to one card, and All Cards restores them', () {
      stats.selectCard(example.halyk.id);
      expect(stats.summary(finance).fullTotal, 35000);

      stats.selectCard(null);
      expect(stats.summary(finance).fullTotal, 97500);
    });

    test('is remembered after a restart', () async {
      stats.selectCard(example.freedom.id);

      final restored = StatsController(await reopenStore(), now: now);

      expect(restored.cardFilter(finance), example.freedom.id);
      expect(restored.summary(finance).fullTotal, 44000);
    });

    test('falls back to All Cards when the saved card was deleted', () {
      stats.selectCard(example.freedom.id);

      finance.deleteCard(example.freedom.id);

      expect(stats.cardFilter(finance), isNull);
      expect(stats.summary(finance).fullTotal, 53500);
    });
  });

  group('category selection', () {
    test('deselecting changes the selected total, not the full total', () {
      stats.toggleCategory(DefaultCategories.travel);

      final summary = stats.summary(finance);
      expect(summary.fullTotal, 97500);
      expect(summary.selectedTotal, 57500);
      expect(stats.isCategorySelected(DefaultCategories.travel), isFalse);

      stats.toggleCategory(DefaultCategories.travel);
      expect(stats.summary(finance).selectedTotal, 97500);
    });

    test('is remembered after a restart', () async {
      stats.toggleCategory(DefaultCategories.food);

      final restored = StatsController(await reopenStore(), now: now);

      expect(restored.isCategorySelected(DefaultCategories.food), isFalse);
      expect(restored.isCategorySelected(DefaultCategories.travel), isTrue);
    });

    test('a category created later is selected by default', () {
      stats.clearCategories(finance.categories.map((c) => c.id));
      stats.selectAllCategories();
      final created = finance.addCategory(
        name: 'Денсаулық',
        colorValue: 0xFF123456,
        iconKey: 'health',
      );
      finance.addExpense(
        cardId: example.kaspi.id,
        categoryId: created.id,
        amount: 500,
        description: 'Дәрі',
        date: DateTime(2026, 10, 7),
        notes: '',
      );

      expect(stats.isCategorySelected(created.id), isTrue);
      expect(stats.summary(finance).selectedTotal, 98000);
    });

    test('clearing and selecting all', () {
      stats.clearCategories(finance.categories.map((c) => c.id));
      expect(stats.summary(finance).selectedTotal, 0);

      stats.selectAllCategories();
      expect(stats.summary(finance).selectedTotal, 97500);
    });
  });

  test('statistics follow edits to the expenses with no extra step', () {
    final expense = finance.expensesForCard(example.kaspi.id).first;

    finance.updateExpense(expense.copyWith(amount: expense.amount + 1000));
    expect(stats.summary(finance).fullTotal, 98500);

    finance.deleteExpense(expense.id);
    expect(stats.summary(finance).fullTotal, 97500 - expense.amount);
  });

  group('mixed currencies', () {
    setUp(() {
      final usd = finance.addCard(
        cardName: 'Wise',
        bankName: '',
        colorValue: 0xFF000000,
        currency: 'USD',
      );
      finance.addExpense(
        cardId: usd.id,
        categoryId: DefaultCategories.travel,
        amount: 40,
        description: 'Hotel',
        date: DateTime(2026, 10, 9),
        notes: '',
      );
    });

    const converter = CurrencyConverter({'USD': 480, 'EUR': 600});

    double? total() => stats.records(finance, converter) == null
        ? null
        : stats.summary(finance, converter: converter).fullTotal;

    test('All Cards is shown in any of the three currencies', () {
      expect(stats.currencies(finance), ['KZT', 'USD', 'EUR']);
      expect(stats.currency(finance), 'KZT');
      expect(total(), 97500 + 40 * 480);

      stats.selectCurrency('USD');
      // Each record is rounded to cents, then they are added.
      expect(total(), 243.12);
    });

    test('a single card starts in its own currency', () {
      final usdCard = finance.cards.firstWhere((c) => c.currency == 'USD');

      stats.selectCard(usdCard.id);

      expect(stats.currency(finance), 'USD');
      expect(total(), 40);
    });

    test('without a rate there are no figures, not partial ones', () {
      expect(stats.records(finance, const CurrencyConverter({})), isNull);
    });

    test('income is counted apart from the expenses', () {
      finance.addExpense(
        cardId: example.kaspi.id,
        categoryId: DefaultCategories.salary,
        amount: 1000,
        description: '',
        date: DateTime(2026, 10, 9),
        notes: '',
        kind: EntryKind.income,
      );
      expect(total(), 97500 + 40 * 480);

      stats.selectKind(EntryKind.income);

      expect(total(), 1000);
      expect(
        stats.summary(finance, converter: converter).shares.single.category.id,
        DefaultCategories.salary,
      );
    });
  });
}
