import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../models/entry_kind.dart';
import '../../models/expense.dart';
import '../../services/analytics_service.dart';
import '../../services/currency_converter.dart';

/// One card as a multi-currency account: its balance, income and spending in
/// each of [currencies], and what was entered in each currency.
class BalancePanel extends StatelessWidget {
  const BalancePanel({
    super.key,
    required this.records,
    required this.currencies,
    required this.currencyOf,
    required this.converter,
    required this.ratesDate,
  });

  /// Every expense and income of the card.
  final List<Expense> records;
  final List<String> currencies;
  final String? Function(Expense) currencyOf;
  final CurrencyConverter converter;
  final DateTime? ratesDate;

  /// [total] of the records in each currency, or a dash without a rate.
  List<String> _inEach(
    Iterable<Expense> records,
    double Function(List<Expense>) total,
  ) {
    return [
      for (final code in currencies)
        () {
          final converted = converter.convertAll(records, code, currencyOf);
          return converted == null
              ? '— $code'
              : formatMoney(total(converted), currency: code);
        }(),
    ];
  }

  static double _sum(List<Expense> records) =>
      sumMoney(records.map((record) => record.amount));

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final caption = AppTextStyles.caption.copyWith(color: muted);
    final date = ratesDate;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Section(
              title: AppStrings.balance,
              amounts: _inEach(records, AnalyticsService.net),
            ),
            const SizedBox(height: AppSpacing.md),
            _Section(
              title: AppStrings.tabIncomes,
              amounts: _inEach(
                records.where((r) => r.kind == EntryKind.income),
                _sum,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _Section(
              title: AppStrings.tabExpenses,
              amounts: _inEach(
                records.where((r) => r.kind == EntryKind.expense),
                _sum,
              ),
            ),
            const Divider(height: AppSpacing.xl),
            Text(AppStrings.byCurrency, style: caption),
            const SizedBox(height: AppSpacing.xs),
            Text(
              formatTotals(
                AnalyticsService.netByCurrency(records, currencyOf),
              ),
              style: AppTextStyles.amount,
            ),
            if (date != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(AppStrings.ratesAsOf(formatDate(date)), style: caption),
            ],
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.amounts});

  final String title;
  final List<String> amounts;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: AppTextStyles.tileTitle),
        for (final amount in amounts)
          // A huge amount shrinks instead of overflowing.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(amount, style: AppTextStyles.amount),
          ),
      ],
    );
  }
}
