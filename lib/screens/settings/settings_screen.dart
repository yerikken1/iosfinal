import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/app_language.dart';
import '../../models/entry_kind.dart';
import '../../models/expense_category.dart';
import '../../providers/finance_provider.dart';
import '../../providers/locale_controller.dart';
import '../../providers/theme_controller.dart';
import '../../widgets/settings/api_key_section.dart';
import '../../widgets/shared/category_avatar.dart';
import '../../widgets/shared/confirm_dialog.dart';
import '../../widgets/shared/content_width.dart';
import '../../widgets/shared/new_category_dialog.dart';

/// Theme choice, category management and the privacy note.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _deleteCategory(
    BuildContext context,
    ExpenseCategory category,
  ) async {
    final finance = context.read<FinanceProvider>();
    if (finance.isCategoryInUse(category.id)) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(AppStrings.categoryInUse)));
      return;
    }
    final confirmed = await confirmDelete(
      context,
      title: AppStrings.delete,
      message: AppStrings.confirmDeleteCategory(
        AppStrings.categoryTitle(category),
      ),
    );
    if (confirmed) {
      finance.deleteCategory(category.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();
    final finance = context.watch<FinanceProvider>();
    final locale = context.watch<LocaleController>();

    return Scaffold(
      appBar: AppBar(title: Text(AppStrings.tabSettings)),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text(AppStrings.languageTitle, style: AppTextStyles.sectionTitle),
            const SizedBox(height: AppSpacing.md),
            SegmentedButton<AppLanguage>(
              showSelectedIcon: false,
              segments: [
                for (final language in AppLanguage.values)
                  ButtonSegment(value: language, label: Text(language.label)),
              ],
              selected: {locale.language},
              onSelectionChanged: (values) =>
                  context.read<LocaleController>().setLanguage(values.first),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(AppStrings.theme, style: AppTextStyles.sectionTitle),
            const SizedBox(height: AppSpacing.md),
            SegmentedButton<ThemeMode>(
              // The check mark would wrap the longer words on a small phone.
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text(AppStrings.themeSystem),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text(AppStrings.themeLight),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text(AppStrings.themeDark),
                ),
              ],
              selected: {theme.mode},
              onSelectionChanged: (modes) => theme.setMode(modes.first),
            ),
            const SizedBox(height: AppSpacing.xl),
            for (final kind in EntryKind.values) ...[
              // The button moves to its own line when both do not fit.
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      kind == EntryKind.income
                          ? AppStrings.incomeCategoriesTitle
                          : AppStrings.categoriesTitle,
                      style: AppTextStyles.sectionTitle,
                    ),
                    TextButton.icon(
                      onPressed: () =>
                          showNewCategoryDialog(context, kind: kind),
                      icon: const Icon(Icons.add),
                      label: Text(AppStrings.newCategory),
                    ),
                  ],
                ),
              ),
              Card(
                child: Column(
                  children: [
                    for (final category in finance.categoriesOf(kind))
                      ListTile(
                        key: ValueKey(category.id),
                        leading: CategoryAvatar(category: category, size: 36),
                        title: Text(AppStrings.categoryTitle(category)),
                        trailing: IconButton(
                          tooltip: AppStrings.delete,
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _deleteCategory(context, category),
                        ),
                      ),
                  ],
                ),
              ),
              if (kind != EntryKind.values.last)
                const SizedBox(height: AppSpacing.lg),
            ],
            const SizedBox(height: AppSpacing.xl),
            const ApiKeySection(),
            const SizedBox(height: AppSpacing.xl),
            Text(AppStrings.privacy, style: AppTextStyles.sectionTitle),
            const SizedBox(height: AppSpacing.sm),
            Text(AppStrings.privacyNote),
          ],
        ),
      ),
    );
  }
}
