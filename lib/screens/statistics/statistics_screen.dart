import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/currencies.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/entry_kind.dart';
import '../../models/expense.dart';
import '../../providers/finance_provider.dart';
import '../../providers/rates_provider.dart';
import '../../providers/stats_controller.dart';
import '../../services/analytics_service.dart';
import '../../widgets/cards/monthly_bar_chart.dart';
import '../../widgets/shared/content_width.dart';
import '../../widgets/shared/empty_state.dart';
import '../../widgets/shared/month_switcher.dart';
import '../../widgets/shared/rates_needed.dart';
import '../../widgets/statistics/card_filter_bar.dart';
import '../../widgets/statistics/category_donut_chart.dart';
import '../../widgets/statistics/category_selection_list.dart';
import '../../widgets/statistics/totals_banner.dart';

/// One monthly dashboard that combines the expenses, or the income, of all
/// cards by category, in the chosen currency.
///
/// The card filter narrows it to one card; the category checkboxes choose
/// what the donut shows. Every number is recalculated from the central list
/// whenever it or a selection changes.
class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final finance = context.watch<FinanceProvider>();
    final stats = context.watch<StatsController>();
    final converter = context.watch<RatesProvider>().converter;
    final currency = stats.currency(finance);
    final records = stats.records(finance, converter);
    final ids = stats.scopeCardIds(finance);
    final converted = finance.entries.any(
      (e) =>
          e.kind == stats.kind &&
          ids.contains(e.cardId) &&
          finance.currencyOf(e) != currency,
    );

    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.tabStatistics)),
      body: finance.cards.isEmpty
          ? EmptyState(
              icon: Icons.pie_chart_outline,
              title: AppStrings.noCards,
              message: AppStrings.noCardsHint,
            )
          : ContentWidth(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  SegmentedButton<EntryKind>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: EntryKind.expense,
                        label: Text(AppStrings.kindExpense),
                      ),
                      ButtonSegment(
                        value: EntryKind.income,
                        label: Text(AppStrings.kindIncome),
                      ),
                    ],
                    selected: {stats.kind},
                    onSelectionChanged: (kinds) =>
                        stats.selectKind(kinds.first),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  MonthSwitcher(
                    month: stats.month,
                    onPrevious: stats.previousMonth,
                    onNext: stats.canGoForward ? stats.nextMonth : null,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  CardFilterBar(
                    cards: finance.cards,
                    selectedCardId: stats.cardFilter(finance),
                    onSelected: stats.selectCard,
                  ),
                  _CurrencyChooser(
                    currencies: stats.currencies(finance),
                    selected: currency,
                    onSelected: stats.selectCurrency,
                    showNote: converted && records != null,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (records == null)
                    const RatesNeeded()
                  else ...[
                    _Dashboard(
                      summary: stats.summary(finance, converter: converter),
                      currency: currency,
                      isIncome: stats.kind == EntryKind.income,
                    ),
                    if (records.isNotEmpty)
                      _Trend(
                        records: records,
                        month: stats.month,
                        currency: currency,
                      ),
                  ],
                ],
              ),
            ),
    );
  }
}

class _CurrencyChooser extends StatelessWidget {
  const _CurrencyChooser({
    required this.currencies,
    required this.selected,
    required this.onSelected,
    required this.showNote,
  });

  final List<String> currencies;
  final String selected;
  final ValueChanged<String> onSelected;

  /// Whether some figures were converted from another currency.
  final bool showNote;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SegmentedButton<String>(
            showSelectedIcon: false,
            segments: [
              for (final code in currencies)
                ButtonSegment(
                  value: code,
                  label: Text('$code ${Currency.symbolOf(code)}'),
                ),
            ],
            selected: {selected},
            onSelectionChanged: (values) => onSelected(values.first),
          ),
          if (showNote) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              AppStrings.convertedNote(selected),
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Dashboard extends StatelessWidget {
  const _Dashboard({
    required this.summary,
    required this.currency,
    required this.isIncome,
  });

  final AnalyticsSummary summary;
  final String currency;
  final bool isIncome;

  @override
  Widget build(BuildContext context) {
    if (summary.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: AppSpacing.xxl),
        child: EmptyState(
          icon: Icons.pie_chart_outline,
          title: isIncome ? AppStrings.noIncomeMonth : AppStrings.noDataMonth,
          message: isIncome
              ? AppStrings.noIncomesHint
              : AppStrings.noExpensesHint,
        ),
      );
    }

    final isFiltered = summary.shares.any((s) => !s.isSelected);

    final chart = Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: summary.selectedShares.isEmpty
            ? SizedBox(
                height: AppConstants.donutHeight,
                child: EmptyState(
                  icon: Icons.pie_chart_outline,
                  title: AppStrings.noCategorySelected,
                ),
              )
            : CategoryDonutChart(
                shares: summary.selectedShares,
                total: summary.selectedTotal,
                currency: currency,
              ),
      ),
    );
    final list = CategorySelectionList(
      shares: summary.shares,
      currency: currency,
      onToggle: (id) => context.read<StatsController>().toggleCategory(id),
      onSelectAll: () => context.read<StatsController>().selectAllCategories(),
      onClear: () => context.read<StatsController>().clearCategories(
        context
            .read<FinanceProvider>()
            .categoriesOf(isIncome ? EntryKind.income : EntryKind.expense)
            .map((c) => c.id),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TotalsBanner(
          summary: summary,
          currency: currency,
          isFiltered: isFiltered,
        ),
        const SizedBox(height: AppSpacing.lg),
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < AppConstants.tabletBreakpoint) {
              return Column(
                children: [
                  chart,
                  const SizedBox(height: AppSpacing.lg),
                  list,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: chart),
                const SizedBox(width: AppSpacing.lg),
                Expanded(child: list),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// The last months as bars, ending at the month on screen.
class _Trend extends StatelessWidget {
  const _Trend({
    required this.records,
    required this.month,
    required this.currency,
  });

  /// Records of every month, already in [currency].
  final List<Expense> records;
  final DateTime month;
  final String currency;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(AppStrings.lastMonths, style: AppTextStyles.sectionTitle),
          const SizedBox(height: AppSpacing.md),
          MonthlyBarChart(
            totals: AnalyticsService.monthlyTotals(
              expenses: records,
              endMonth: month,
              months: AppConstants.barChartMonths,
            ),
            currency: currency,
            color: AppColors.red,
          ),
        ],
      ),
    );
  }
}
