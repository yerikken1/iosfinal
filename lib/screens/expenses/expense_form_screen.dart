import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/currencies.dart';
import '../../core/utils/formatters.dart';
import '../../models/entry_kind.dart';
import '../../models/expense.dart';
import '../../providers/finance_provider.dart';
import '../../widgets/shared/category_avatar.dart';
import '../../widgets/shared/new_category_dialog.dart';

/// A form to add an expense or income, or to edit [expense] when one is given.
class ExpenseFormScreen extends StatefulWidget {
  const ExpenseFormScreen({
    super.key,
    this.expense,
    this.initialCardId,
    this.initialKind = EntryKind.expense,
  });

  final Expense? expense;

  /// What a new record starts as; the user can switch it.
  final EntryKind initialKind;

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
  late EntryKind _kind;

  /// Null until picked: a new record then follows the card's currency.
  String? _currency;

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
      text: expense == null ? '' : AppStrings.typedDescription(expense),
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
    _kind = expense?.kind ?? widget.initialKind;
    _currency = expense == null ? null : finance.currencyOf(expense);
    final categoryId = expense?.categoryId ?? _firstCategoryId(finance);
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

  String? _firstCategoryId(FinanceProvider finance) {
    final categories = finance.categoriesOf(_kind);
    return categories.isEmpty ? null : categories.first.id;
  }

  /// The currency the amount is typed in.
  String _currencyFor(FinanceProvider finance) {
    final cardId = _cardId;
    return _currency ??
        (cardId == null ? null : finance.cardById(cardId)?.currency) ??
        AppConstants.defaultCurrency;
  }

  void _setKind(EntryKind kind) {
    final finance = context.read<FinanceProvider>();
    setState(() {
      _kind = kind;
      _categoryId = _firstCategoryId(finance);
    });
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
    final category = await showNewCategoryDialog(context, kind: _kind);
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
    final amount = parseAmount(_amountController.text)!;
    final notes = _notesController.text.trim();

    final existing = widget.expense;
    if (existing == null) {
      finance.addExpense(
        cardId: _cardId!,
        categoryId: categoryId,
        amount: amount,
        description: description,
        date: _date,
        notes: notes,
        kind: _kind,
        currency: _currencyFor(finance),
      );
    } else {
      finance.updateExpense(
        existing.copyWith(
          cardId: _cardId,
          categoryId: categoryId,
          amount: amount,
          description: description,
          date: _date,
          notes: notes,
          kind: _kind,
          currency: _currencyFor(finance),
        ),
      );
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final finance = context.watch<FinanceProvider>();
    final isIncome = _kind == EntryKind.income;
    final currency = _currencyFor(finance);
    final cardCurrency = _cardId == null
        ? null
        : finance.cardById(_cardId!)?.currency;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing
              ? (isIncome ? AppStrings.editIncome : AppStrings.editExpense)
              : (isIncome ? AppStrings.addIncome : AppStrings.addExpense),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              SegmentedButton<EntryKind>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: EntryKind.expense,
                    label: Text(AppStrings.kindExpense),
                  ),
                  ButtonSegment(
                    value: EntryKind.income,
                    label: Text(AppStrings.kindIncome),
                  ),
                ],
                selected: {_kind},
                onSelectionChanged: (kinds) => _setKind(kinds.first),
              ),
              const SizedBox(height: AppSpacing.lg),
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _cardId,
                decoration: InputDecoration(labelText: AppStrings.card),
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
                  suffixText: Currency.symbolOf(currency),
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
              const SizedBox(height: AppSpacing.md),
              SegmentedButton<String>(
                showSelectedIcon: false,
                segments: [
                  // A record being edited may be in a currency of its own.
                  for (final code in {
                    ...Currency.withAccountCodes(cardCurrency),
                    currency,
                  })
                    ButtonSegment(
                      value: code,
                      label: Text(code),
                    ),
                ],
                selected: {currency},
                onSelectionChanged: (codes) =>
                    setState(() => _currency = codes.first),
              ),
              const SizedBox(height: AppSpacing.lg),
              DropdownButtonFormField<String>(
                // A new list of categories needs a new field.
                key: ValueKey(_kind),
                isExpanded: true,
                initialValue: _categoryId,
                decoration: InputDecoration(labelText: AppStrings.category),
                items: [
                  for (final category in finance.categoriesOf(_kind))
                    DropdownMenuItem(
                      value: category.id,
                      child: Row(
                        children: [
                          CategoryAvatar(category: category, size: 28),
                          const SizedBox(width: AppSpacing.md),
                          Flexible(
                            child: Text(
                              AppStrings.categoryTitle(category),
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
                  label: Text(AppStrings.newCategory),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _descriptionController,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: AppStrings.description,
                  hintText: isIncome
                      ? AppStrings.incomeDescriptionHint
                      : AppStrings.descriptionHint,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: AppStrings.date,
                    suffixIcon: const Icon(Icons.calendar_today),
                  ),
                  child: Text(formatDate(_date)),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: AppStrings.notes),
              ),
              const SizedBox(height: AppSpacing.xl),
              FilledButton(onPressed: _submit, child: Text(AppStrings.save)),
            ],
          ),
        ),
      ),
    );
  }
}
