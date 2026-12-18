import '../core/constants/currencies.dart';
import '../core/utils/formatters.dart';
import '../models/expense.dart';
import '../models/expense_category.dart';

/// How much one category contributes to the chart.
class CategoryShare {
  const CategoryShare({
    required this.category,
    required this.amount,
    required this.percent,
    required this.isSelected,
  });

  final ExpenseCategory category;
  final double amount;

  /// Share of the selected total, 0-100; 0 for a deselected category.
  final double percent;
  final bool isSelected;
}

/// Monthly spending grouped by category, before and after the selection.
class AnalyticsSummary {
  const AnalyticsSummary({
    required this.fullTotal,
    required this.selectedTotal,
    required this.shares,
  });

  /// Everything spent in the scope, whatever categories are selected.
  final double fullTotal;

  /// Spending in the selected categories only; the chart shows this one.
  final double selectedTotal;

  /// Every category with spending, largest first.
  final List<CategoryShare> shares;

  List<CategoryShare> get selectedShares =>
      shares.where((share) => share.isSelected).toList();

  bool get isEmpty => shares.isEmpty;

  /// Selected total as a share of the full total, 0-100.
  double get selectedPercentOfFull =>
      fullTotal == 0 ? 0 : selectedTotal / fullTotal * 100;
}

/// Spending for one calendar month, used by the per-card bar chart.
class MonthTotal {
  const MonthTotal({required this.month, required this.total});

  final DateTime month;
  final double total;
}

/// Pure aggregation over the one central expense list; knows no widgets.
abstract final class AnalyticsService {
  static bool isSameMonth(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month;

  /// Expenses matching every given filter; a null filter matches everything.
  ///
  /// A non-empty [query] must appear in the title or the notes, ignoring case.
  /// [titleOf] gives the title shown on screen; without it the saved
  /// description is searched.
  static List<Expense> filter(
    List<Expense> expenses, {
    String? cardId,
    String? categoryId,
    DateTime? from,
    DateTime? to,
    String query = '',
    String Function(Expense)? titleOf,
  }) {
    final start = from == null
        ? null
        : DateTime(from.year, from.month, from.day);
    final end = to == null ? null : DateTime(to.year, to.month, to.day);
    final needle = query.trim().toLowerCase();

    return expenses.where((expense) {
      if (needle.isNotEmpty &&
          !(titleOf?.call(expense) ?? expense.description)
              .toLowerCase()
              .contains(needle) &&
          !expense.notes.toLowerCase().contains(needle)) {
        return false;
      }
      final day = DateTime(
        expense.date.year,
        expense.date.month,
        expense.date.day,
      );
      return (cardId == null || expense.cardId == cardId) &&
          (categoryId == null || expense.categoryId == categoryId) &&
          (start == null || !day.isBefore(start)) &&
          (end == null || !day.isAfter(end));
    }).toList();
  }

  /// Groups the expenses of [month] by category.
  ///
  /// [cardIds] limits the cards counted; null counts every card.
  /// [hiddenCategoryIds] are left out of the selected total and the
  /// percentages, which are relative to that selected total.
  static AnalyticsSummary summarize({
    required List<Expense> expenses,
    required List<ExpenseCategory> categories,
    required DateTime month,
    Set<String>? cardIds,
    Set<String> hiddenCategoryIds = const {},
  }) {
    final entered = <String, List<double>>{};
    for (final expense in expenses) {
      if (isSameMonth(expense.date, month) &&
          (cardIds == null || cardIds.contains(expense.cardId))) {
        entered.putIfAbsent(expense.categoryId, () => []).add(expense.amount);
      }
    }
    final amounts = {
      for (final entry in entered.entries) entry.key: sumMoney(entry.value),
    };

    final fullTotal = sumMoney(
      categories.map((category) => amounts[category.id] ?? 0),
    );
    final selectedTotal = sumMoney(
      categories
          .where((category) => !hiddenCategoryIds.contains(category.id))
          .map((category) => amounts[category.id] ?? 0),
    );

    final shares = <CategoryShare>[
      for (final category in categories)
        if ((amounts[category.id] ?? 0) > 0)
          CategoryShare(
            category: category,
            amount: amounts[category.id]!,
            isSelected: !hiddenCategoryIds.contains(category.id),
            percent:
                hiddenCategoryIds.contains(category.id) || selectedTotal == 0
                ? 0
                : amounts[category.id]! / selectedTotal * 100,
          ),
    ]..sort((a, b) => b.amount.compareTo(a.amount));

    return AnalyticsSummary(
      fullTotal: fullTotal,
      selectedTotal: selectedTotal,
      shares: shares,
    );
  }

  /// Income minus expenses; every record must be in the same currency.
  static double net(Iterable<Expense> records) =>
      sumMoney(records.map((record) => record.signedAmount));

  /// Income minus expenses, separately for each currency the records are in.
  static Map<String, double> netByCurrency(
    Iterable<Expense> records,
    String? Function(Expense) currencyOf,
  ) {
    final entered = <String, List<double>>{};
    for (final record in records) {
      final currency = currencyOf(record);
      if (currency != null) {
        entered.putIfAbsent(currency, () => []).add(record.signedAmount);
      }
    }
    // Always in the same order, whatever was entered last.
    return {
      for (final currency in Currency.all)
        if (entered.containsKey(currency.code))
          currency.code: sumMoney(entered[currency.code]!),
    };
  }

  /// Total spent in [month] on the cards in [cardIds] (null means all).
  static double monthTotal({
    required List<Expense> expenses,
    required DateTime month,
    Set<String>? cardIds,
  }) {
    return sumMoney([
      for (final expense in expenses)
        if (isSameMonth(expense.date, month) &&
            (cardIds == null || cardIds.contains(expense.cardId)))
          expense.amount,
    ]);
  }

  /// Totals for the [months] months ending at [endMonth], oldest first.
  static List<MonthTotal> monthlyTotals({
    required List<Expense> expenses,
    required DateTime endMonth,
    required int months,
    Set<String>? cardIds,
  }) {
    return [
      for (var back = months - 1; back >= 0; back--)
        () {
          final month = DateTime(endMonth.year, endMonth.month - back);
          return MonthTotal(
            month: month,
            total: monthTotal(
              expenses: expenses,
              month: month,
              cardIds: cardIds,
            ),
          );
        }(),
    ];
  }
}
