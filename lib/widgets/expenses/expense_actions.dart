import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_strings.dart';
import '../../models/entry_kind.dart';
import '../../models/expense.dart';
import '../../providers/finance_provider.dart';
import '../../screens/cards/card_form_screen.dart';
import '../../screens/expenses/expense_form_screen.dart';
import '../shared/confirm_dialog.dart';

/// Opens the form for a new record of [kind], or for [expense] if given.
///
/// A new record needs a card, so without one the user is sent to add a card.
Future<void> openExpenseForm(
  BuildContext context, {
  Expense? expense,
  String? cardId,
  EntryKind kind = EntryKind.expense,
}) async {
  final finance = context.read<FinanceProvider>();
  if (expense == null && finance.cards.isEmpty) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(AppStrings.addCardFirst)));
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const CardFormScreen()),
    );
    return;
  }
  if (!context.mounted) {
    return;
  }
  await Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => ExpenseFormScreen(
        expense: expense,
        initialCardId: cardId,
        initialKind: kind,
      ),
    ),
  );
}

/// Deletes [expense] after the user confirms.
Future<void> deleteExpenseWithConfirm(
  BuildContext context,
  Expense expense,
) async {
  final finance = context.read<FinanceProvider>();
  final isIncome = expense.kind == EntryKind.income;
  final title = AppStrings.expenseTitle(
    expense,
    finance.categoryById(expense.categoryId),
  );
  final confirmed = await confirmDelete(
    context,
    title: isIncome
        ? AppStrings.deleteIncomeTitle
        : AppStrings.deleteExpenseTitle,
    message: isIncome
        ? AppStrings.confirmDeleteIncome(title)
        : AppStrings.confirmDeleteExpense(title),
  );
  if (confirmed) {
    finance.deleteExpense(expense.id);
  }
}
