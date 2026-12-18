import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../models/bank_card.dart';
import '../../models/expense.dart';
import '../../providers/finance_provider.dart';
import '../../services/analytics_service.dart';
import '../../widgets/cards/balance_card_view.dart';
import '../../widgets/cards/delete_card_dialog.dart';
import '../../widgets/shared/content_width.dart';
import '../../widgets/shared/empty_state.dart';
import 'card_detail_screen.dart';
import 'card_form_screen.dart';

/// Lists every card with what was spent on it this month.
class CardsScreen extends StatelessWidget {
  const CardsScreen({super.key});

  void _openForm(BuildContext context, {BankCard? card}) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => CardFormScreen(card: card)),
    );
  }

  void _openDetail(BuildContext context, BankCard card) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CardDetailScreen(cardId: card.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final finance = context.watch<FinanceProvider>();
    final cards = finance.cards;

    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.tabCards)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: Text(AppStrings.addCard),
      ),
      body: cards.isEmpty
          ? EmptyState(
              icon: Icons.credit_card,
              title: AppStrings.noCards,
              message: AppStrings.noCardsHint,
            )
          : ContentWidth(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppConstants.fabClearance,
                ),
                itemCount: cards.length + 1,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return const _MonthSummary();
                  }
                  final card = cards[index - 1];
                  return _CardItem(
                    card: card,
                    onOpen: () => _openDetail(context, card),
                    onEdit: () => _openForm(context, card: card),
                  );
                },
              ),
            ),
    );
  }
}

/// This month's spending and income of all cards, side by side.
class _MonthSummary extends StatelessWidget {
  const _MonthSummary();

  @override
  Widget build(BuildContext context) {
    final finance = context.watch<FinanceProvider>();
    final now = DateTime.now();
    bool isThisMonth(Expense e) => AnalyticsService.isSameMonth(e.date, now);
    final scheme = Theme.of(context).colorScheme;
    final color = scheme.onPrimaryContainer;

    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(formatMonthYear(now), style: TextStyle(color: color)),
            const SizedBox(height: AppSpacing.md),
            // Gives the line between the columns their height.
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _MonthTotals(
                      label: AppStrings.tabExpenses,
                      totals: finance.totalsByCurrency(
                        finance.expenses.where(isThisMonth),
                      ),
                      income: false,
                      color: color,
                    ),
                  ),
                  VerticalDivider(
                    width: AppSpacing.xl,
                    thickness: 1,
                    color: color.withValues(alpha: 0.4),
                  ),
                  Expanded(
                    child: _MonthTotals(
                      label: AppStrings.tabIncomes,
                      totals: finance.totalsByCurrency(
                        finance.incomes.where(isThisMonth),
                      ),
                      income: true,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One side of the summary: a heading and a line for every currency.
class _MonthTotals extends StatelessWidget {
  const _MonthTotals({
    required this.label,
    required this.totals,
    required this.income,
    required this.color,
  });

  final String label;
  final Map<String, double> totals;
  final bool income;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final lines = totals.isEmpty
        ? [formatMoney(0)]
        : [
            for (final entry in totals.entries)
              formatSigned(entry.value, income: income, currency: entry.key),
          ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: color)),
        const SizedBox(height: AppSpacing.xs),
        for (final line in lines)
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              line,
              // Without this the row is measured as if the amount wrapped.
              softWrap: false,
              style: AppTextStyles.bigAmount.copyWith(color: color),
            ),
          ),
      ],
    );
  }
}

class _CardItem extends StatelessWidget {
  const _CardItem({
    required this.card,
    required this.onOpen,
    required this.onEdit,
  });

  final BankCard card;
  final VoidCallback onOpen;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onOpen,
      child: Hero(
        tag: 'bank-card-${card.id}',
        child: BalanceCardView(
          card: card,
          trailing: PopupMenuButton<_CardAction>(
            iconColor: AppColors.white,
            onSelected: (action) => switch (action) {
              _CardAction.edit => onEdit(),
              _CardAction.delete => deleteCardWithConfirm(context, card),
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: _CardAction.edit,
                child: Text(AppStrings.edit),
              ),
              PopupMenuItem(
                value: _CardAction.delete,
                child: Text(AppStrings.delete),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _CardAction { edit, delete }
