import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/formatters.dart';
import '../../models/bank_card.dart';
import '../../models/expense.dart';
import '../../providers/finance_provider.dart';

/// Asks to delete [card] and what to do with its expenses and income.
///
/// When the card has records and another card exists, the user can move the
/// records there instead of deleting them. Returns true if the card was
/// deleted.
///
/// Moving to a card of another currency asks for an exchange rate and
/// converts the amounts with it.
Future<bool> deleteCardWithConfirm(BuildContext context, BankCard card) async {
  final finance = context.read<FinanceProvider>();
  final expenses = finance.entriesForCard(card.id);
  final others = finance.cards.where((c) => c.id != card.id).toList();

  final result = await showDialog<_DeleteChoice>(
    context: context,
    builder: (_) =>
        _DeleteCardDialog(card: card, expenses: expenses, otherCards: others),
  );
  if (result == null) {
    return false;
  }
  finance.deleteCard(
    card.id,
    moveToCardId: result.moveToCardId,
    rate: result.rate,
  );
  return true;
}

class _DeleteChoice {
  const _DeleteChoice(this.moveToCardId, this.rate);

  final String? moveToCardId;
  final double? rate;
}

class _DeleteCardDialog extends StatefulWidget {
  const _DeleteCardDialog({
    required this.card,
    required this.expenses,
    required this.otherCards,
  });

  final BankCard card;
  final List<Expense> expenses;
  final List<BankCard> otherCards;

  @override
  State<_DeleteCardDialog> createState() => _DeleteCardDialogState();
}

class _DeleteCardDialogState extends State<_DeleteCardDialog> {
  final _rateController = TextEditingController();
  bool _move = false;
  late String _targetId = widget.otherCards.isEmpty
      ? ''
      : widget.otherCards.first.id;

  bool get _canMove =>
      widget.expenses.isNotEmpty && widget.otherCards.isNotEmpty;

  BankCard? get _target {
    for (final card in widget.otherCards) {
      if (card.id == _targetId) {
        return card;
      }
    }
    return null;
  }

  /// The records in the card's own currency; only these get converted.
  List<Expense> get _convertible => [
    for (final e in widget.expenses)
      if ((e.currency ?? widget.card.currency) == widget.card.currency) e,
  ];

  /// True when moving would put some amounts into another currency.
  bool get _needsRate =>
      _canMove &&
      _move &&
      _target?.currency != widget.card.currency &&
      _convertible.isNotEmpty;

  double? get _rate => parseRate(_rateController.text);

  bool _isRateUsable(FinanceProvider finance) {
    final rate = _rate;
    return rate != null && finance.isConversionValid(widget.card.id, rate);
  }

  @override
  void dispose() {
    _rateController.dispose();
    super.dispose();
  }

  Widget _rateSection(BankCard target, FinanceProvider finance) {
    final rate = _rate;
    final valid = _isRateUsable(finance);
    final converted = valid
        ? sumMoney(_convertible.map((e) => convertAmount(e.amount, rate!)))
        : null;

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _rateController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: AppStrings.rateLabel(
                widget.card.currency,
                target.currency,
              ),
              errorText: _rateController.text.trim().isEmpty
                  ? null
                  : rate == null
                  ? AppStrings.invalidRate
                  : valid
                  ? null
                  : AppStrings.conversionOutOfRange,
            ),
          ),
          if (converted != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              AppStrings.convertedPreview(
                formatMoney(converted, currency: target.currency),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final finance = context.watch<FinanceProvider>();
    final canDelete = !_needsRate || _isRateUsable(finance);

    return AlertDialog(
      title: Text(AppStrings.deleteCardTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.confirmDeleteCard(
                widget.card.cardName,
                widget.expenses.length,
              ),
            ),
            if (_canMove)
              RadioGroup<bool>(
                groupValue: _move,
                onChanged: (value) => setState(() => _move = value ?? false),
                child: Column(
                  children: [
                    RadioListTile<bool>(
                      contentPadding: EdgeInsets.zero,
                      value: false,
                      title: Text(AppStrings.deleteCardWithExpenses),
                    ),
                    RadioListTile<bool>(
                      contentPadding: EdgeInsets.zero,
                      value: true,
                      title: Text(AppStrings.moveExpenses),
                    ),
                  ],
                ),
              ),
            if (_canMove && _move)
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: _targetId,
                decoration: InputDecoration(labelText: AppStrings.moveTo),
                items: [
                  for (final card in widget.otherCards)
                    DropdownMenuItem(
                      value: card.id,
                      child: Text(
                        '${card.cardName} · ${card.currency}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (value) => setState(() {
                  _targetId = value ?? _targetId;
                  _rateController.clear();
                }),
              ),
            if (_needsRate) _rateSection(_target!, finance),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.cancel),
        ),
        FilledButton(
          onPressed: canDelete
              ? () => Navigator.pop(
                  context,
                  _DeleteChoice(
                    _canMove && _move ? _targetId : null,
                    _needsRate ? _rate : null,
                  ),
                )
              : null,
          child: Text(AppStrings.delete),
        ),
      ],
    );
  }
}
