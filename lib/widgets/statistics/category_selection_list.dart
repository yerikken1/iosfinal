import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../services/analytics_service.dart';

/// The categories of the month with a checkbox each, to pick the chart's data.
///
/// A selected row shows its percent of the selected total; a deselected row
/// keeps its amount but shows no percent, since it is not in the chart.
class CategorySelectionList extends StatelessWidget {
  const CategorySelectionList({
    super.key,
    required this.shares,
    required this.currency,
    required this.onToggle,
    required this.onSelectAll,
    required this.onClear,
  });

  final List<CategoryShare> shares;
  final String currency;
  final ValueChanged<String> onToggle;
  final VoidCallback onSelectAll;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final selectedCount = shares.where((s) => s.isSelected).length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${AppStrings.categoriesTitle} · '
                      '${AppStrings.selectedOfTotal(selectedCount, shares.length)}',
                      style: AppTextStyles.tileTitle,
                    ),
                  ),
                  TextButton(
                    onPressed: selectedCount == shares.length
                        ? onClear
                        : onSelectAll,
                    child: Text(
                      selectedCount == shares.length
                          ? AppStrings.clearAll
                          : AppStrings.selectAll,
                    ),
                  ),
                ],
              ),
            ),
            for (final share in shares)
              _CategoryRow(
                key: ValueKey(share.category.id),
                share: share,
                currency: currency,
                onToggle: () => onToggle(share.category.id),
              ),
          ],
        ),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    super.key,
    required this.share,
    required this.currency,
    required this.onToggle,
  });

  final CategoryShare share;
  final String currency;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final textColor = share.isSelected ? null : muted;

    return InkWell(
      onTap: onToggle,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        child: Row(
          children: [
            Checkbox(
              value: share.isSelected,
              activeColor: share.category.color,
              onChanged: (_) => onToggle(),
            ),
            CircleAvatar(backgroundColor: share.category.color, radius: 6),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(
                AppStrings.categoryTitle(share.category),
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.tileTitle.copyWith(color: textColor),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppConstants.tileAmountMaxWidth,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      formatMoney(share.amount, currency: currency),
                      style: AppTextStyles.amount.copyWith(color: textColor),
                    ),
                    Text(
                      share.isSelected ? formatPercent(share.percent) : '—',
                      style: AppTextStyles.caption.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
        ),
      ),
    );
  }
}
