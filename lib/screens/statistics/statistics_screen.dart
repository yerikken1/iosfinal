import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/currencies.dart';
import '../../providers/finance_provider.dart';
import '../../providers/stats_controller.dart';
import '../../services/analytics_service.dart';
import '../../widgets/shared/content_width.dart';
import '../../widgets/shared/empty_state.dart';
import '../../widgets/shared/month_switcher.dart';
import '../../widgets/statistics/card_filter_bar.dart';
import '../../widgets/statistics/category_donut_chart.dart';
import '../../widgets/statistics/category_selection_list.dart';
import '../../widgets/statistics/totals_banner.dart';

/// One monthly dashboard that combines the expenses of all cards by category.
///
/// The card filter narrows it to one card; the category checkboxes choose
/// what the donut shows. Every number is recalculated from the central
/// expense list whenever it or a selection changes.
class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final finance = context.watch<FinanceProvider>();
    final stats = context.watch<StatsController>();

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.tabStatistics)),
      body: finance.cards.isEmpty
          ? const EmptyState(
              icon: Icons.pie_chart_outline,
              title: AppStrings.noCards,
              message: AppStrings.noCardsHint,
            )
          : ContentWidth(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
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
                  if (stats.needsCurrencyChoice(finance))
                    _CurrencyChooser(
                      currencies: stats.currencies(finance),
                      selected: stats.currency(finance),
                      onSelected: stats.selectCurrency,
                    ),
                  const SizedBox(height: AppSpacing.lg),
                  _Dashboard(
                    summary: stats.summary(finance),
                    currency: stats.currency(finance),
                  ),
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
  });

  final List<String> currencies;
  final String selected;
  final ValueChanged<String> onSelected;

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
          const SizedBox(height: AppSpacing.xs),
          Text(
            AppStrings.mixedCurrencies,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _Dashboard extends StatelessWidget {
  const _Dashboard({required this.summary, required this.currency});

  final AnalyticsSummary summary;
  final String currency;

  @override
  Widget build(BuildContext context) {
    if (summary.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: AppSpacing.xxl),
        child: EmptyState(
          icon: Icons.pie_chart_outline,
          title: AppStrings.noDataMonth,
          message: AppStrings.noExpensesHint,
        ),
      );
    }

    final isFiltered = summary.shares.any((s) => !s.isSelected);

    final chart = Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: summary.selectedShares.isEmpty
            ? const SizedBox(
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
        context.read<FinanceProvider>().categories.map((c) => c.id),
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
