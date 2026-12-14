import 'package:flutter_test/flutter_test.dart';
import 'package:pocket/data/models/default_categories.dart';
import 'package:pocket/data/models/expense.dart';
import 'package:pocket/providers/finance_provider.dart';
import 'package:pocket/services/analytics_service.dart';

import '../support/fixtures.dart';

void main() {
  late FinanceProvider finance;
  late SpecExample example;

  setUp(() async {
    finance = FinanceProvider(await createStore());
    example = SpecExample(finance);
  });

  AnalyticsSummary summarize({
    Set<String>? cardIds,
    Set<String> hidden = const {},
  }) => AnalyticsService.summarize(
    expenses: finance.expenses,
    categories: finance.categories,
    month: fixtureMonth,
    cardIds: cardIds,
    hiddenCategoryIds: hidden,
  );

  double amountOf(AnalyticsSummary summary, String categoryId) =>
      summary.shares.firstWhere((s) => s.category.id == categoryId).amount;

  group('summarize across all cards', () {
    test('combines each category over every card', () {
      final summary = summarize();

      expect(amountOf(summary, DefaultCategories.food), 12000);
      expect(amountOf(summary, DefaultCategories.transport), 1500);
      expect(amountOf(summary, DefaultCategories.shopping), 12000);
      expect(amountOf(summary, DefaultCategories.education), 25000);
      expect(amountOf(summary, DefaultCategories.entertainment), 7000);
      expect(amountOf(summary, DefaultCategories.travel), 40000);
      expect(summary.fullTotal, 97500);
      expect(summary.selectedTotal, 97500);
    });

    test('percentages add up to 100 and sort the largest first', () {
      final summary = summarize();

      final sum = summary.shares.fold<double>(0, (s, c) => s + c.percent);
      expect(sum, closeTo(100, 1e-9));
      expect(summary.shares.first.category.id, DefaultCategories.travel);
      expect(summary.shares.first.percent, closeTo(40000 / 97500 * 100, 1e-9));
    });
  });

  group('summarize for one card', () {
    test('counts only that card', () {
      final summary = summarize(cardIds: {example.kaspi.id});

      expect(summary.fullTotal, 18500);
      expect(amountOf(summary, DefaultCategories.food), 5000);
      expect(
        summary.shares.map((s) => s.category.id),
        isNot(contains(DefaultCategories.travel)),
      );
    });

    test('an empty card scope counts nothing', () {
      expect(summarize(cardIds: {}).isEmpty, isTrue);
    });
  });

  group('category selection', () {
    test('percentages are relative to the selected total', () {
      final summary = summarize(
        hidden: {
          DefaultCategories.education,
          DefaultCategories.entertainment,
          DefaultCategories.travel,
        },
      );

      expect(summary.fullTotal, 97500);
      expect(summary.selectedTotal, 25500);
      expect(summary.selectedPercentOfFull, closeTo(25500 / 97500 * 100, 1e-9));
      final food = summary.shares.firstWhere(
        (s) => s.category.id == DefaultCategories.food,
      );
      expect(food.percent, closeTo(12000 / 25500 * 100, 1e-9));
      expect(
        summary.selectedShares.fold<double>(0, (s, c) => s + c.percent),
        closeTo(100, 1e-9),
      );
    });

    test('a deselected category keeps its amount but has no percent', () {
      final travel = summarize(hidden: {DefaultCategories.travel}).shares
          .firstWhere((s) => s.category.id == DefaultCategories.travel);

      expect(travel.isSelected, isFalse);
      expect(travel.amount, 40000);
      expect(travel.percent, 0);
    });

    test('deselecting everything gives a zero selected total', () {
      final summary = summarize(
        hidden: finance.categories.map((c) => c.id).toSet(),
      );

      expect(summary.selectedTotal, 0);
      expect(summary.selectedShares, isEmpty);
      expect(summary.selectedPercentOfFull, 0);
      expect(summary.fullTotal, 97500);
    });
  });

  group('months', () {
    test('only the requested calendar month is counted', () {
      finance
        ..addExpense(
          cardId: example.kaspi.id,
          categoryId: DefaultCategories.food,
          amount: 100,
          description: 'last day of September',
          date: DateTime(2026, 9, 30, 23, 59),
          notes: '',
        )
        ..addExpense(
          cardId: example.kaspi.id,
          categoryId: DefaultCategories.food,
          amount: 200,
          description: 'first day of November',
          date: DateTime(2026, 11),
          notes: '',
        );

      expect(summarize().fullTotal, 97500);
      expect(
        AnalyticsService.monthTotal(
          expenses: finance.expenses,
          month: DateTime(2025, 10),
        ),
        0,
      );
    });

    test('monthlyTotals returns the last months, oldest first', () {
      final totals = AnalyticsService.monthlyTotals(
        expenses: finance.expensesForCard(example.freedom.id),
        endMonth: fixtureMonth,
        months: 6,
      );

      expect(totals.length, 6);
      expect(totals.first.month, DateTime(2026, 5));
      expect(totals.last.month, fixtureMonth);
      expect(totals.last.total, 44000);
      expect(totals.take(5).every((t) => t.total == 0), isTrue);
    });

    test('monthlyTotals crosses a year boundary', () {
      final totals = AnalyticsService.monthlyTotals(
        expenses: const <Expense>[],
        endMonth: DateTime(2026, 2),
        months: 3,
      );

      expect(totals.map((t) => t.month), [
        DateTime(2025, 12),
        DateTime(2026),
        DateTime(2026, 2),
      ]);
    });
  });

  group('filter', () {
    test('filters by card, category and an inclusive date range', () {
      final all = finance.expenses;

      expect(AnalyticsService.filter(all).length, 8);
      expect(AnalyticsService.filter(all, cardId: example.halyk.id).length, 3);
      expect(
        AnalyticsService.filter(all, categoryId: DefaultCategories.food).length,
        3,
      );
      expect(
        AnalyticsService.filter(
          all,
          cardId: example.kaspi.id,
          categoryId: DefaultCategories.food,
        ).single.amount,
        5000,
      );
      expect(
        AnalyticsService.filter(
          all,
          from: DateTime(2026, 10, 5),
          to: DateTime(2026, 10, 5),
        ).length,
        8,
      );
      expect(
        AnalyticsService.filter(all, from: DateTime(2026, 10, 6)),
        isEmpty,
      );
      expect(AnalyticsService.filter(all, to: DateTime(2026, 10, 4)), isEmpty);
    });
  });
  group('sums in whole cents', () {
    late FinanceProvider decimals;

    setUp(() async {
      decimals = FinanceProvider(await createStore());
      final card = decimals.addCard(
        cardName: 'Cents',
        bankName: '',
        colorValue: 0xFFE53935,
        currency: 'KZT',
      );
      for (var i = 0; i < 10; i++) {
        decimals.addExpense(
          cardId: card.id,
          categoryId: DefaultCategories.food,
          amount: 0.1,
          description: 'tenth',
          date: DateTime(2026, 10, 5),
          notes: '',
        );
      }
    });

    test('ten expenses of 0.1 make exactly 1 in the month total', () {
      final total = AnalyticsService.monthTotal(
        expenses: decimals.expenses,
        month: fixtureMonth,
      );

      expect(total, 1.0);
    });

    test('summarize gives exactly 1 for the category and both totals', () {
      final summary = AnalyticsService.summarize(
        expenses: decimals.expenses,
        categories: decimals.categories,
        month: fixtureMonth,
      );

      expect(amountOf(summary, DefaultCategories.food), 1.0);
      expect(summary.fullTotal, 1.0);
      expect(summary.selectedTotal, 1.0);
    });
  });
}
