import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/debouncer.dart';
import '../../core/utils/formatters.dart';
import '../../models/entry_kind.dart';
import '../../models/expense.dart';
import '../../providers/finance_provider.dart';
import '../../services/analytics_service.dart';
import '../../widgets/expenses/expense_actions.dart';
import '../../widgets/expenses/expense_filter_bar.dart';
import '../../widgets/expenses/expense_search_field.dart';
import '../../widgets/shared/content_width.dart';
import '../../widgets/shared/empty_state.dart';
import '../../widgets/shared/expense_tile.dart';

/// Lists the expenses or the income of every card, filterable by card,
/// category and date.
class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  EntryKind _kind = EntryKind.expense;
  String? _cardId;
  String? _categoryId;
  DateTimeRange? _dateRange;

  /// The text the list is filtered by; follows the search box after a pause.
  String _query = '';

  final TextEditingController _searchController = TextEditingController();
  final Debouncer _debouncer = Debouncer();

  @override
  void dispose() {
    _debouncer.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// Applies the typed text only once the user stops typing.
  void _onSearchChanged(String text) {
    _debouncer.run(() {
      if (mounted) {
        setState(() => _query = text.trim());
      }
    });
  }

  void _clearSearch() {
    _debouncer.cancel();
    _searchController.clear();
    setState(() => _query = '');
  }

  @override
  Widget build(BuildContext context) {
    final finance = context.watch<FinanceProvider>();
    final cardId = _cardId != null && finance.cardById(_cardId!) != null
        ? _cardId
        : null;
    final isIncome = _kind == EntryKind.income;
    final visible = AnalyticsService.filter(
      isIncome ? finance.incomes : finance.expenses,
      cardId: cardId,
      categoryId: _categoryId,
      from: _dateRange?.start,
      to: _dateRange?.end,
      query: _query,
      titleOf: (expense) => AppStrings.expenseTitle(
        expense,
        finance.categoryById(expense.categoryId),
      ),
    );
    final hasFilter =
        cardId != null ||
        _categoryId != null ||
        _dateRange != null ||
        _query.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isIncome ? AppStrings.tabIncomes : AppStrings.tabExpenses,
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () =>
            openExpenseForm(context, cardId: cardId, kind: _kind),
        icon: const Icon(Icons.add),
        label: Text(isIncome ? AppStrings.addIncome : AppStrings.addExpense),
      ),
      body: ContentWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                0,
              ),
              child: SegmentedButton<EntryKind>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: EntryKind.expense,
                    label: Text(AppStrings.tabExpenses),
                  ),
                  ButtonSegment(
                    value: EntryKind.income,
                    label: Text(AppStrings.tabIncomes),
                  ),
                ],
                selected: {_kind},
                // Each side has its own categories, so that filter resets.
                onSelectionChanged: (kinds) => setState(() {
                  _kind = kinds.first;
                  _categoryId = null;
                }),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                0,
              ),
              child: ExpenseSearchField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                onCleared: _clearSearch,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: ExpenseFilterBar(
                cards: finance.cards,
                categories: finance.categoriesOf(_kind),
                cardId: cardId,
                categoryId: _categoryId,
                dateRange: _dateRange,
                onCardChanged: (id) => setState(() => _cardId = id),
                onCategoryChanged: (id) => setState(() => _categoryId = id),
                onDateRangeChanged: (range) =>
                    setState(() => _dateRange = range),
              ),
            ),
            if (visible.isNotEmpty)
              _TotalRow(
                label: hasFilter ? AppStrings.filteredTotal : AppStrings.total,
                total: formatTotals(finance.totalsByCurrency(visible)),
              ),
            Expanded(
              child: visible.isEmpty
                  ? EmptyState(
                      icon: Icons.receipt_long,
                      title: isIncome
                          ? AppStrings.noIncomes
                          : AppStrings.noExpenses,
                      message: isIncome
                          ? AppStrings.noIncomesHint
                          : AppStrings.noExpensesHint,
                      action: hasFilter
                          ? TextButton(
                              onPressed: () {
                                _debouncer.cancel();
                                _searchController.clear();
                                setState(() {
                                  _cardId = null;
                                  _categoryId = null;
                                  _dateRange = null;
                                  _query = '';
                                });
                              },
                              child: Text(AppStrings.resetFilters),
                            )
                          : null,
                    )
                  : _ExpenseList(expenses: visible),
            ),
          ],
        ),
      ),
    );
  }
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({required this.label, required this.total});

  final String label;
  final String total;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTextStyles.sectionTitle)),
          Flexible(
            child: Text(
              total,
              style: AppTextStyles.amount,
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpenseList extends StatelessWidget {
  const _ExpenseList({required this.expenses});

  final List<Expense> expenses;

  @override
  Widget build(BuildContext context) {
    final finance = context.watch<FinanceProvider>();

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppConstants.fabClearance,
      ),
      itemCount: expenses.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
      itemBuilder: (context, index) {
        final expense = expenses[index];
        return ExpenseTile(
          key: ValueKey(expense.id),
          expense: expense,
          card: finance.cardById(expense.cardId),
          category: finance.categoryById(expense.categoryId),
          onEdit: () => openExpenseForm(context, expense: expense),
          onDelete: () => deleteExpenseWithConfirm(context, expense),
        );
      },
    );
  }
}
