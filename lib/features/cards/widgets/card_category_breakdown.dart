import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/formatters.dart';
import '../../../services/analytics_service.dart';
import '../../shared/category_avatar.dart';

/// A month's spending on one card, one row per category with a share bar.
class CardCategoryBreakdown extends StatelessWidget {
  const CardCategoryBreakdown({
    super.key,
    required this.summary,
    required this.currency,
  });

  final AnalyticsSummary summary;
  final String currency;

  @override
  Widget build(BuildContext context) {
    if (summary.isEmpty) {
      return const Text(AppStrings.noDataMonth);
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            for (final share in summary.shares)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: _BreakdownRow(
                  share: share,
                  fullTotal: summary.fullTotal,
                  currency: currency,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.share,
    required this.fullTotal,
    required this.currency,
  });

  final CategoryShare share;
  final double fullTotal;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final fraction = fullTotal == 0 ? 0.0 : share.amount / fullTotal;

    return Row(
      children: [
        CategoryAvatar(category: share.category, size: 32),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      share.category.name,
                      style: AppTextStyles.tileTitle,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppConstants.tileAmountMaxWidth,
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        formatMoney(share.amount, currency: currency),
                        style: AppTextStyles.amount,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              LinearProgressIndicator(
                value: fraction,
                color: share.category.color,
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
