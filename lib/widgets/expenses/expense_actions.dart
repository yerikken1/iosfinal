import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_strings.dart';
import '../../models/expense.dart';
import '../../providers/finance_provider.dart';
import '../../screens/cards/card_form_screen.dart';
import '../../screens/expenses/expense_form_screen.dart';
import '../shared/confirm_dialog.dart';

/// Opens the expense form for a new expense, or for [expense] if given.
///
/// A new expense needs a card, so without one the user is sent to add a card.
Future<void> openExpenseForm(
  BuildContext context, {
  Expense? expense,
  String? cardId,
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
      builder: (_) =>
          ExpenseFormScreen(expense: expense, initialCardId: cardId),
    ),
  );
}

/// Deletes [expense] after the user confirms.
Future<void> deleteExpenseWithConfirm(
  BuildContext context,
  Expense expense,
) async {
  final finance = context.read<FinanceProvider>();
  final confirmed = await confirmDelete(
    context,
    title: AppStrings.deleteExpenseTitle,
    message: AppStrings.confirmDeleteExpense(
      AppStrings.expenseTitle(
        expense,
        finance.categoryById(expense.categoryId),
      ),
    ),
  );
  if (confirmed) {
    finance.deleteExpense(expense.id);
  }
}
