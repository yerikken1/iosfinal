import 'package:flutter/material.dart';

import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../services/analytics_service.dart';

/// Shows the full monthly total and, apart from it, the selected total.
///
/// When every category is selected the two are equal and only one line is
/// shown; otherwise the selected total is labeled as a filtered figure.
class TotalsBanner extends StatelessWidget {
  const TotalsBanner({
    super.key,
    required this.summary,
    required this.currency,
    required this.isFiltered,
  });

  final AnalyticsSummary summary;
  final String currency;

  /// True when at least one category with spending is deselected.
  final bool isFiltered;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _Figure(
                label: AppStrings.monthTotal,
                value: formatMoney(summary.fullTotal, currency: currency),
                color: scheme.onPrimaryContainer,
              ),
            ),
            if (isFiltered) ...[
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: _Figure(
                  label: AppStrings.selectedTotal,
                  value: formatMoney(summary.selectedTotal, currency: currency),
                  detail:
                      '${formatPercent(summary.selectedPercentOfFull)} '
                      '${AppStrings.shareOfMonth}',
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({
    required this.label,
    required this.value,
    required this.color,
    this.detail,
  });

  final String label;
  final String value;
  final String? detail;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: color)),
        const SizedBox(height: AppSpacing.xs),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: AppTextStyles.bigAmount.copyWith(color: color),
          ),
        ),
        if (detail != null)
          Text(detail!, style: AppTextStyles.caption.copyWith(color: color)),
      ],
    );
  }
}
