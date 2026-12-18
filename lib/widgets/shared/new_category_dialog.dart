import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../models/category_icons.dart';
import '../../models/entry_kind.dart';
import '../../models/expense_category.dart';
import '../../providers/finance_provider.dart';
import 'color_swatch_picker.dart';

/// Lets the user create a category; returns it, or null if cancelled.
Future<ExpenseCategory?> showNewCategoryDialog(
  BuildContext context, {
  EntryKind kind = EntryKind.expense,
}) {
  return showDialog<ExpenseCategory>(
    context: context,
    builder: (_) => _NewCategoryDialog(kind: kind),
  );
}

class _NewCategoryDialog extends StatefulWidget {
  const _NewCategoryDialog({required this.kind});

  final EntryKind kind;

  @override
  State<_NewCategoryDialog> createState() => _NewCategoryDialogState();
}

class _NewCategoryDialogState extends State<_NewCategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  int _colorValue = AppColors.categoryPalette.first.toARGB32();
  String _iconKey = CategoryIcons.fallbackKey;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final category = context.read<FinanceProvider>().addCategory(
      name: _nameController.text.trim(),
      colorValue: _colorValue,
      iconKey: _iconKey,
      kind: widget.kind,
    );
    Navigator.pop(context, category);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(AppStrings.newCategory),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _nameController,
                autofocus: true,
                maxLength: AppConstants.maxCategoryNameLength,
                decoration: InputDecoration(labelText: AppStrings.categoryName),
                validator: (value) => value == null || value.trim().isEmpty
                    ? AppStrings.required
                    : null,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(AppStrings.cardColor),
              const SizedBox(height: AppSpacing.sm),
              ColorSwatchPicker(
                colors: AppColors.categoryPalette,
                selectedValue: _colorValue,
                onChanged: (value) => setState(() => _colorValue = value),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(AppStrings.categoryIcon),
              const SizedBox(height: AppSpacing.sm),
              _IconPicker(
                selectedKey: _iconKey,
                onChanged: (key) => setState(() => _iconKey = key),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(AppStrings.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(AppStrings.add)),
      ],
    );
  }
}

class _IconPicker extends StatelessWidget {
  const _IconPicker({required this.selectedKey, required this.onChanged});

  final String selectedKey;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final entry in CategoryIcons.all.entries)
          IconButton.filledTonal(
            isSelected: entry.key == selectedKey,
            onPressed: () => onChanged(entry.key),
            style: entry.key == selectedKey
                ? IconButton.styleFrom(
                    backgroundColor: scheme.primary,
                    foregroundColor: scheme.onPrimary,
                  )
                : null,
            icon: Icon(entry.value),
          ),
      ],
    );
  }
}
