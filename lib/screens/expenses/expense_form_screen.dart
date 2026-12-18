import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/currencies.dart';
import '../../core/utils/formatters.dart';
import '../../models/expense.dart';
import '../../providers/finance_provider.dart';
import '../../widgets/shared/category_avatar.dart';
import '../../widgets/shared/new_category_dialog.dart';

/// A form to add an expense, or to edit [expense] when one is given.
class ExpenseFormScreen extends StatefulWidget {
  const ExpenseFormScreen({super.key, this.expense, this.initialCardId});

  final Expense? expense;

  /// Card preselected for a new expense, e.g. when opened from a card.
  final String? initialCardId;

  @override
  State<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends State<ExpenseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _notesController;
  late String? _cardId;
  late String? _categoryId;
  late DateTime _date;

  bool get _isEditing => widget.expense != null;

  @override
  void initState() {
    super.initState();
    final expense = widget.expense;
    final finance = context.read<FinanceProvider>();

    _amountController = TextEditingController(
      text: expense == null ? '' : _plainAmount(expense.amount),
    );
    _descriptionController = TextEditingController(
      text: expense?.description ?? '',
    );
    _notesController = TextEditingController(text: expense?.notes ?? '');
    // An id that no longer matches a card or category is left empty, so the
    // dropdown asks for a valid one instead of keeping a dangling id.
    final cardId =
        expense?.cardId ??
        widget.initialCardId ??
        (finance.cards.isEmpty ? null : finance.cards.first.id);
    _cardId = cardId != null && finance.cardById(cardId) != null
        ? cardId
        : null;
    final categoryId =
        expense?.categoryId ??
        (finance.categories.isEmpty ? null : finance.categories.first.id);
    _categoryId = categoryId != null && finance.categoryById(categoryId) != null
        ? categoryId
        : null;
    _date = expense?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  static String _plainAmount(double amount) {
    final text = amount.toStringAsFixed(2);
    return text.endsWith('.00') ? text.substring(0, text.length - 3) : text;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(today) ? today : _date,
      firstDate: DateTime(2000),
      lastDate: today,
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  Future<void> _createCategory() async {
    final category = await showNewCategoryDialog(context);
    if (category != null) {
      setState(() => _categoryId = category.id);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final finance = context.read<FinanceProvider>();
    final categoryId = _categoryId!;
    final description = _descriptionController.text.trim();
    final fallbackTitle = finance.categoryById(categoryId)?.name ?? '';
    final amount = parseAmount(_amountController.text)!;
    final notes = _notesController.text.trim();

    final existing = widget.expense;
    if (existing == null) {
      finance.addExpense(
        cardId: _cardId!,
        categoryId: categoryId,
        amount: amount,
        description: description.isEmpty ? fallbackTitle : description,
        date: _date,
        notes: notes,
      );
    } else {
      finance.updateExpense(
        existing.copyWith(
          cardId: _cardId,
          categoryId: categoryId,
          amount: amount,
          description: description.isEmpty ? fallbackTitle : description,
          date: _date,
          notes: notes,
        ),
      );
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final finance = context.watch<FinanceProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? AppStrings.editExpense : AppStrings.addExpense,
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _cardId,
                decoration: const InputDecoration(labelText: AppStrings.card),
                items: [
                  for (final card in finance.cards)
                    DropdownMenuItem(
                      value: card.id,
                      child: Text(
                        '${card.cardName} · ${card.currency}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) => setState(() => _cardId = value),
                validator: (value) =>
                    value == null ? AppStrings.required : null,
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: AppStrings.amount,
                  suffixText: _cardId == null
                      ? null
                      : Currency.symbolOf(
                          finance.cardById(_cardId!)?.currency ??
                              AppConstants.defaultCurrency,
                        ),
                ),
                validator: (value) {
                  final text = value ?? '';
                  if (isAmountTooLarge(text)) {
                    return AppStrings.amountTooLarge;
                  }
                  return parseAmount(text) == null
                      ? AppStrings.invalidAmount
                      : null;
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _categoryId,
                decoration: const InputDecoration(
                  labelText: AppStrings.category,
                ),
                items: [
                  for (final category in finance.categories)
                    DropdownMenuItem(
                      value: category.id,
                      child: Row(
                        children: [
                          CategoryAvatar(category: category, size: 28),
                          const SizedBox(width: AppSpacing.md),
                          Flexible(
                            child: Text(
                              category.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
                onChanged: (value) => setState(() => _categoryId = value),
                validator: (value) =>
                    value == null ? AppStrings.required : null,
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _createCategory,
                  icon: const Icon(Icons.add),
                  label: const Text(AppStrings.newCategory),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _descriptionController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: AppStrings.description,
                  hintText: AppStrings.descriptionHint,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: AppStrings.date,
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(formatDate(_date)),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(labelText: AppStrings.notes),
              ),
              const SizedBox(height: AppSpacing.xl),
              FilledButton(
                onPressed: _submit,
                child: const Text(AppStrings.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
