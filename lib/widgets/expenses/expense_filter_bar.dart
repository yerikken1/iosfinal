import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/utils/formatters.dart';
import '../../models/bank_card.dart';
import '../../models/expense_category.dart';

/// The card, category and date filters of the expense list.
class ExpenseFilterBar extends StatelessWidget {
  const ExpenseFilterBar({
    super.key,
    required this.cards,
    required this.categories,
    required this.cardId,
    required this.categoryId,
    required this.dateRange,
    required this.onCardChanged,
    required this.onCategoryChanged,
    required this.onDateRangeChanged,
  });

  final List<BankCard> cards;
  final List<ExpenseCategory> categories;
  final String? cardId;
  final String? categoryId;
  final DateTimeRange? dateRange;
  final ValueChanged<String?> onCardChanged;
  final ValueChanged<String?> onCategoryChanged;
  final ValueChanged<DateTimeRange?> onDateRangeChanged;

  static const String _all = '';

  String _cardLabel() {
    for (final card in cards) {
      if (card.id == cardId) {
        return card.cardName;
      }
    }
    return AppStrings.allCards;
  }

  String _categoryLabel() {
    for (final category in categories) {
      if (category.id == categoryId) {
        return AppStrings.categoryTitle(category);
      }
    }
    return AppStrings.allCategories;
  }

  String _dateLabel() {
    final range = dateRange;
    if (range == null) {
      return AppStrings.anyDate;
    }
    return '${formatDate(range.start)} – ${formatDate(range.end)}';
  }

  Future<void> _pickRange(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: dateRange,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 1, 12, 31),
    );
    if (picked != null) {
      onDateRangeChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _MenuChip(
            icon: Icons.credit_card,
            label: _cardLabel(),
            isActive: cardId != null,
            onSelected: (value) => onCardChanged(value.isEmpty ? null : value),
            entries: [
              MapEntry(_all, AppStrings.allCards),
              for (final card in cards) MapEntry(card.id, card.cardName),
            ],
          ),
          const SizedBox(width: AppSpacing.sm),
          _MenuChip(
            icon: Icons.category,
            label: _categoryLabel(),
            isActive: categoryId != null,
            onSelected: (value) =>
                onCategoryChanged(value.isEmpty ? null : value),
            entries: [
              MapEntry(_all, AppStrings.allCategories),
              for (final category in categories)
                MapEntry(category.id, AppStrings.categoryTitle(category)),
            ],
          ),
          const SizedBox(width: AppSpacing.sm),
          InputChip(
            avatar: const Icon(Icons.date_range, size: 18),
            label: Text(_dateLabel()),
            selected: dateRange != null,
            onPressed: () => _pickRange(context),
            onDeleted: dateRange == null
                ? null
                : () => onDateRangeChanged(null),
          ),
        ],
      ),
    );
  }
}

class _MenuChip extends StatelessWidget {
  const _MenuChip({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.entries,
    required this.onSelected,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final List<MapEntry<String, String>> entries;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: onSelected,
      itemBuilder: (context) => [
        for (final entry in entries)
          PopupMenuItem(value: entry.key, child: Text(entry.value)),
      ],
      child: IgnorePointer(
        child: FilterChip(
          avatar: Icon(icon, size: 18),
          label: Text(label),
          selected: isActive,
          onSelected: (_) {},
        ),
      ),
    );
  }
}
