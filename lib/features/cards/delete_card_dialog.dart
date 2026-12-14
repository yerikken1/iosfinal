import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_strings.dart';
import '../../data/models/bank_card.dart';
import '../../providers/finance_provider.dart';

/// Asks to delete [card] and what to do with its expenses.
///
/// When the card has expenses and another card exists, the user can move the
/// expenses there instead of deleting them. Returns true if the card was
/// deleted.
Future<bool> deleteCardWithConfirm(BuildContext context, BankCard card) async {
  final finance = context.read<FinanceProvider>();
  final count = finance.expensesForCard(card.id).length;
  final others = finance.cards.where((c) => c.id != card.id).toList();

  final result = await showDialog<_DeleteChoice>(
    context: context,
    builder: (_) =>
        _DeleteCardDialog(card: card, expenseCount: count, otherCards: others),
  );
  if (result == null) {
    return false;
  }
  finance.deleteCard(card.id, moveToCardId: result.moveToCardId);
  return true;
}

class _DeleteChoice {
  const _DeleteChoice(this.moveToCardId);

  final String? moveToCardId;
}

class _DeleteCardDialog extends StatefulWidget {
  const _DeleteCardDialog({
    required this.card,
    required this.expenseCount,
    required this.otherCards,
  });

  final BankCard card;
  final int expenseCount;
  final List<BankCard> otherCards;

  @override
  State<_DeleteCardDialog> createState() => _DeleteCardDialogState();
}

class _DeleteCardDialogState extends State<_DeleteCardDialog> {
  bool _move = false;
  late String _targetId = widget.otherCards.isEmpty
      ? ''
      : widget.otherCards.first.id;

  bool get _canMove => widget.expenseCount > 0 && widget.otherCards.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(AppStrings.deleteCardTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.confirmDeleteCard(
                widget.card.cardName,
                widget.expenseCount,
              ),
            ),
            if (_canMove)
              RadioGroup<bool>(
                groupValue: _move,
                onChanged: (value) => setState(() => _move = value ?? false),
                child: const Column(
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
                initialValue: _targetId,
                decoration: const InputDecoration(labelText: AppStrings.moveTo),
                items: [
                  for (final card in widget.otherCards)
                    DropdownMenuItem(
                      value: card.id,
                      child: Text('${card.cardName} · ${card.currency}'),
                    ),
                ],
                onChanged: (value) =>
                    setState(() => _targetId = value ?? _targetId),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(AppStrings.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            _DeleteChoice(_canMove && _move ? _targetId : null),
          ),
          child: const Text(AppStrings.delete),
        ),
      ],
    );
  }
}
