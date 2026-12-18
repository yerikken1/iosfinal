import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../models/bank_card.dart';
import '../../models/entry_kind.dart';
import '../../models/expense.dart';
import '../../models/expense_category.dart';
import 'category_avatar.dart';

/// One expense or income as a card: category icon, title, card and date, amount, menu.
///
/// A [category] or [card] that can no longer be found is shown as
/// "uncategorized" or with a "?" instead of a currency, so the expense never vanishes
/// from the list while still counting in the totals.
class ExpenseTile extends StatelessWidget {
  const ExpenseTile({
    super.key,
    required this.expense,
    required this.category,
    required this.card,
    required this.onEdit,
    required this.onDelete,
    this.showCard = true,
  });

  final Expense expense;
  final ExpenseCategory? category;
  final BankCard? card;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  /// Hide the card name where every row belongs to the same card.
  final bool showCard;

  String get _currency => card == null
      ? AppConstants.unknownCurrency
      : expense.currency ?? card!.currency;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final shownCategory = category ?? _unknownCategory;
    final subtitle = [
      AppStrings.categoryTitle(shownCategory),
      if (showCard && card != null) card!.cardName,
      formatDate(expense.date),
    ].join(' · ');

    return Card(
      child: InkWell(
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.xs,
            AppSpacing.sm,
          ),
          child: Row(
            children: [
              CategoryAvatar(category: shownCategory),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.expenseTitle(expense, category),
                      style: AppTextStyles.tileTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      subtitle,
                      style: AppTextStyles.caption.copyWith(color: muted),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppConstants.tileAmountMaxWidth,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    formatSigned(
                      expense.amount,
                      income: expense.kind == EntryKind.income,
                      currency: _currency,
                    ),
                    style: AppTextStyles.amount,
                  ),
                ),
              ),
              PopupMenuButton<_ExpenseAction>(
                onSelected: (action) => switch (action) {
                  _ExpenseAction.edit => onEdit(),
                  _ExpenseAction.delete => onDelete(),
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: _ExpenseAction.edit,
                    child: Text(AppStrings.edit),
                  ),
                  PopupMenuItem(
                    value: _ExpenseAction.delete,
                    child: Text(AppStrings.delete),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final ExpenseCategory _unknownCategory = ExpenseCategory(
  id: '',
  // Never shown: categoryName translates the empty id.
  name: '',
  colorValue: 0xFF9E9E9E,
  createdAt: DateTime(2000),
);

enum _ExpenseAction { edit, delete }
