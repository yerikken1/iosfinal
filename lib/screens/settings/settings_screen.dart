import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/expense_category.dart';
import '../../providers/finance_provider.dart';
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
        ..showSnackBar(const SnackBar(content: Text(AppStrings.categoryInUse)));
      return;
    }
    final confirmed = await confirmDelete(
      context,
      title: AppStrings.delete,
      message: AppStrings.confirmDeleteCategory(category.name),
    );
    if (confirmed) {
      finance.deleteCategory(category.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeController>();
    final finance = context.watch<FinanceProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.tabSettings)),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            const Text(AppStrings.theme, style: AppTextStyles.sectionTitle),
            const SizedBox(height: AppSpacing.md),
            SegmentedButton<ThemeMode>(
              segments: const [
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
            Row(
              children: [
                const Expanded(
                  child: Text(
                    AppStrings.categoriesTitle,
                    style: AppTextStyles.sectionTitle,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => showNewCategoryDialog(context),
                  icon: const Icon(Icons.add),
                  label: const Text(AppStrings.newCategory),
                ),
              ],
            ),
            Card(
              child: Column(
                children: [
                  for (final category in finance.categories)
                    ListTile(
                      key: ValueKey(category.id),
                      leading: CategoryAvatar(category: category, size: 36),
                      title: Text(category.name),
                      trailing: IconButton(
                        tooltip: AppStrings.delete,
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _deleteCategory(context, category),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            const ApiKeySection(),
            const SizedBox(height: AppSpacing.xl),
            const Text(AppStrings.privacy, style: AppTextStyles.sectionTitle),
            const SizedBox(height: AppSpacing.sm),
            const Text(AppStrings.privacyNote),
          ],
        ),
      ),
    );
  }
}
