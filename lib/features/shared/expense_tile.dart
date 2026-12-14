import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/bank_card.dart';
import '../../data/models/expense.dart';
import '../../data/models/expense_category.dart';
import 'category_avatar.dart';

/// One expense as a card: category icon, title, card and date, amount, menu.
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
  final ExpenseCategory category;
  final BankCard card;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  /// Hide the card name where every row belongs to the same card.
  final bool showCard;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final subtitle = [
      category.name,
      if (showCard) card.cardName,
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
              CategoryAvatar(category: category),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expense.description,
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
              Text(
                formatMoney(expense.amount, currency: card.currency),
                style: AppTextStyles.amount,
              ),
              PopupMenuButton<_ExpenseAction>(
                onSelected: (action) => switch (action) {
                  _ExpenseAction.edit => onEdit(),
                  _ExpenseAction.delete => onDelete(),
                },
                itemBuilder: (context) => const [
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

enum _ExpenseAction { edit, delete }
