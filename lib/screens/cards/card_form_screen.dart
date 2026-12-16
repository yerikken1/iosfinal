import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/currencies.dart';
import '../../core/theme/app_colors.dart';
import '../../models/bank_card.dart';
import '../../providers/finance_provider.dart';
import '../../widgets/shared/color_swatch_picker.dart';

/// A form to add a card, or to edit [card] when one is given.
///
/// It asks only for a name, bank, color and currency: never a card number,
/// CVV, PIN or password.
class CardFormScreen extends StatefulWidget {
  const CardFormScreen({super.key, this.card});

  final BankCard? card;

  @override
  State<CardFormScreen> createState() => _CardFormScreenState();
}

class _CardFormScreenState extends State<CardFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _bankController;
  late int _colorValue;
  late String _currency;

  bool get _isEditing => widget.card != null;

  @override
  void initState() {
    super.initState();
    final card = widget.card;
    _nameController = TextEditingController(text: card?.cardName ?? '');
    _bankController = TextEditingController(text: card?.bankName ?? '');
    _colorValue = card?.colorValue ?? AppColors.cardPalette.first.toARGB32();
    _currency = card?.currency ?? AppConstants.defaultCurrency;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bankController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final finance = context.read<FinanceProvider>();
    final name = _nameController.text.trim();
    final bank = _bankController.text.trim();

    final existing = widget.card;
    if (existing == null) {
      finance.addCard(
        cardName: name,
        bankName: bank,
        colorValue: _colorValue,
        currency: _currency,
      );
    } else {
      finance.updateCard(
        existing.copyWith(
          cardName: name,
          bankName: bank,
          colorValue: _colorValue,
          currency: _currency,
        ),
      );
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final currencyLocked =
        _isEditing &&
        !context.watch<FinanceProvider>().canChangeCurrency(widget.card!.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? AppStrings.editCard : AppStrings.addCard),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: !_isEditing,
                maxLength: AppConstants.maxCardNameLength,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: AppStrings.cardName,
                  hintText: AppStrings.cardNameHint,
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? AppStrings.required
                    : null,
              ),
              const SizedBox(height: AppSpacing.sm),
              TextFormField(
                controller: _bankController,
                maxLength: AppConstants.maxBankNameLength,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: AppStrings.bankName,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<String>(
                initialValue: _currency,
                decoration: InputDecoration(
                  labelText: AppStrings.currency,
                  helperText: currencyLocked
                      ? AppStrings.currencyLockedHint
                      : null,
                  helperMaxLines: 2,
                ),
                items: [
                  for (final currency in Currency.all)
                    DropdownMenuItem(
                      value: currency.code,
                      child: Text('${currency.code} ${currency.symbol}'),
                    ),
                ],
                onChanged: currencyLocked
                    ? null
                    : (value) => setState(() => _currency = value ?? _currency),
              ),
              const SizedBox(height: AppSpacing.xl),
              const Text(AppStrings.cardColor),
              const SizedBox(height: AppSpacing.md),
              ColorSwatchPicker(
                colors: AppColors.cardPalette,
                selectedValue: _colorValue,
                onChanged: (value) => setState(() => _colorValue = value),
              ),
              const SizedBox(height: AppSpacing.xl),
              const _PrivacyNote(),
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

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.lock_outline, size: 20, color: scheme.onSurfaceVariant),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            AppStrings.privacyNote,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ),
      ],
    );
  }
}
