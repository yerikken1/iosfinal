import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../models/bank_card.dart';
import '../../providers/finance_provider.dart';
import '../../services/analytics_service.dart';
import '../../widgets/cards/bank_card_view.dart';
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
      appBar: AppBar(title: const Text(AppStrings.tabCards)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text(AppStrings.addCard),
      ),
      body: cards.isEmpty
          ? const EmptyState(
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

class _MonthSummary extends StatelessWidget {
  const _MonthSummary();

  @override
  Widget build(BuildContext context) {
    final finance = context.watch<FinanceProvider>();
    final now = DateTime.now();
    final thisMonth = finance.expenses.where(
      (e) => AnalyticsService.isSameMonth(e.date, now),
    );
    final scheme = Theme.of(context).colorScheme;

    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${AppStrings.monthTotalAllCards} · ${formatMonthYear(now)}',
              style: TextStyle(color: scheme.onPrimaryContainer),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              formatTotals(finance.totalsByCurrency(thisMonth)),
              style: AppTextStyles.bigAmount.copyWith(
                color: scheme.onPrimaryContainer,
              ),
            ),
          ],
        ),
      ),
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
    final finance = context.watch<FinanceProvider>();
    final monthTotal = AnalyticsService.monthTotal(
      expenses: finance.expensesForCard(card.id),
      month: DateTime.now(),
    );

    return GestureDetector(
      onTap: onOpen,
      child: Hero(
        tag: 'bank-card-${card.id}',
        child: BankCardView(
          card: card,
          caption: AppStrings.thisMonth,
          amount: formatMoney(monthTotal, currency: card.currency),
          trailing: PopupMenuButton<_CardAction>(
            iconColor: AppColors.white,
            onSelected: (action) => switch (action) {
              _CardAction.edit => onEdit(),
              _CardAction.delete => deleteCardWithConfirm(context, card),
            },
            itemBuilder: (context) => const [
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
