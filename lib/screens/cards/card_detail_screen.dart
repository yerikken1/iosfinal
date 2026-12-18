import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../models/expense.dart';
import '../../providers/finance_provider.dart';
import '../../routing/app_routes.dart';
import '../../services/analytics_service.dart';
import '../../widgets/cards/bank_card_view.dart';
import '../../widgets/cards/card_category_breakdown.dart';
import '../../widgets/cards/delete_card_dialog.dart';
import '../../widgets/cards/monthly_bar_chart.dart';
import '../../widgets/expenses/expense_actions.dart';
import '../../widgets/shared/content_width.dart';
import '../../widgets/shared/expense_tile.dart';
import '../../widgets/shared/month_switcher.dart';
import 'card_form_screen.dart';

/// One card's month total, category breakdown, monthly chart and history.
///
/// Everything is read from the central expense list and filtered by this
/// card's id, so it only ever shows this card's expenses.
class CardDetailScreen extends StatefulWidget {
  const CardDetailScreen({super.key, required this.cardId});

  final String cardId;

  @override
  State<CardDetailScreen> createState() => _CardDetailScreenState();
}

class _CardDetailScreenState extends State<CardDetailScreen> {
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  bool get _canGoForward {
    final now = DateTime.now();
    return _month.isBefore(DateTime(now.year, now.month));
  }

  void _shiftMonth(int delta) {
    setState(() => _month = DateTime(_month.year, _month.month + delta));
  }

  Future<void> _copyLink(String cardId) async {
    await Clipboard.setData(ClipboardData(text: AppRoutes.cardLink(cardId)));
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text(AppStrings.linkCopied)));
  }

  Future<void> _delete() async {
    final card = context.read<FinanceProvider>().cardById(widget.cardId);
    if (card == null) {
      return;
    }
    final deleted = await deleteCardWithConfirm(context, card);
    if (deleted && mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final finance = context.watch<FinanceProvider>();
    final card = finance.cardById(widget.cardId);
    if (card == null) {
      return const Scaffold();
    }

    final expenses = finance.expensesForCard(card.id);
    final summary = AnalyticsService.summarize(
      expenses: expenses,
      categories: finance.categories,
      month: _month,
    );
    final totals = AnalyticsService.monthlyTotals(
      expenses: expenses,
      endMonth: _month,
      months: AppConstants.barChartMonths,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(card.cardName),
        actions: [
          IconButton(
            tooltip: AppStrings.copyLink,
            icon: const Icon(Icons.link),
            onPressed: () => _copyLink(card.id),
          ),
          IconButton(
            tooltip: AppStrings.edit,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => CardFormScreen(card: card),
              ),
            ),
          ),
          IconButton(
            tooltip: AppStrings.delete,
            icon: const Icon(Icons.delete_outline),
            onPressed: _delete,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => openExpenseForm(context, cardId: card.id),
        icon: const Icon(Icons.add),
        label: const Text(AppStrings.addExpense),
      ),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppConstants.fabClearance,
          ),
          children: [
            Hero(
              tag: 'bank-card-${card.id}',
              child: BankCardView(
                card: card,
                caption:
                    '${AppStrings.monthExpenses} · ${formatMonthYear(_month)}',
                amount: formatMoney(summary.fullTotal, currency: card.currency),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            MonthSwitcher(
              month: _month,
              onPrevious: () => _shiftMonth(-1),
              onNext: _canGoForward ? () => _shiftMonth(1) : null,
            ),
            const SizedBox(height: AppSpacing.md),
            const Text(AppStrings.breakdown, style: AppTextStyles.sectionTitle),
            const SizedBox(height: AppSpacing.sm),
            CardCategoryBreakdown(summary: summary, currency: card.currency),
            const SizedBox(height: AppSpacing.xl),
            const Text(
              AppStrings.lastMonths,
              style: AppTextStyles.sectionTitle,
            ),
            const SizedBox(height: AppSpacing.md),
            MonthlyBarChart(
              totals: totals,
              currency: card.currency,
              color: card.color,
            ),
            const SizedBox(height: AppSpacing.xl),
            const Text(AppStrings.history, style: AppTextStyles.sectionTitle),
            const SizedBox(height: AppSpacing.sm),
            if (expenses.isEmpty)
              const Text(AppStrings.noExpensesOnCard)
            else
              for (final expense in expenses)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: _HistoryTile(expense: expense),
                ),
          ],
        ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.expense});

  final Expense expense;

  @override
  Widget build(BuildContext context) {
    final finance = context.watch<FinanceProvider>();

    return ExpenseTile(
      key: ValueKey(expense.id),
      expense: expense,
      card: finance.cardById(expense.cardId),
      category: finance.categoryById(expense.categoryId),
      showCard: false,
      onEdit: () => openExpenseForm(context, expense: expense),
      onDelete: () => deleteExpenseWithConfirm(context, expense),
    );
  }
}
