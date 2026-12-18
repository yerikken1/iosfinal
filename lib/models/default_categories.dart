import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import 'entry_kind.dart';
import 'expense_category.dart';

/// The categories created on the very first launch.
abstract final class DefaultCategories {
  static const String food = 'category-food';
  static const String transport = 'category-transport';
  static const String shopping = 'category-shopping';
  static const String education = 'category-education';
  static const String entertainment = 'category-entertainment';
  static const String travel = 'category-travel';

  static const String salary = 'income-salary';
  static const String scholarship = 'income-scholarship';
  static const String transfer = 'income-transfer';
  static const String gift = 'income-gift';
  static const String otherIncome = 'income-other';

  /// Gives a saved built-in category the current palette color, so data from
  /// an older version matches the rest of the app. Others are left as they are.
  static ExpenseCategory withCurrentColor(ExpenseCategory saved) {
    for (final category in [...create(), ...createIncome()]) {
      if (category.id == saved.id) {
        return ExpenseCategory(
          id: saved.id,
          name: saved.name,
          colorValue: category.colorValue,
          iconKey: saved.iconKey,
          createdAt: saved.createdAt,
          kind: saved.kind,
        );
      }
    }
    return saved;
  }

  static List<ExpenseCategory> createIncome() {
    final now = DateTime.now();
    ExpenseCategory income(String id, String name, Color color, String icon) =>
        ExpenseCategory(
          id: id,
          name: name,
          colorValue: color.toARGB32(),
          iconKey: icon,
          createdAt: now,
          kind: EntryKind.income,
        );
    return [
      income(salary, 'Жалақы', AppColors.red, 'work'),
      income(scholarship, 'Стипендия', AppColors.wine, 'school'),
      income(transfer, 'Аударым', AppColors.transport, 'transfer'),
      income(gift, 'Сыйлық', AppColors.shopping, 'gift'),
      income(otherIncome, 'Басқа кіріс', AppColors.entertainment, 'savings'),
    ];
  }

  static List<ExpenseCategory> create() {
    final now = DateTime.now();
    return [
      ExpenseCategory(
        id: food,
        name: 'Тамақ',
        colorValue: AppColors.food.toARGB32(),
        iconKey: 'restaurant',
        createdAt: now,
      ),
      ExpenseCategory(
        id: transport,
        name: 'Көлік',
        colorValue: AppColors.transport.toARGB32(),
        iconKey: 'bus',
        createdAt: now,
      ),
      ExpenseCategory(
        id: shopping,
        name: 'Сауда',
        colorValue: AppColors.shopping.toARGB32(),
        iconKey: 'shopping',
        createdAt: now,
      ),
      ExpenseCategory(
        id: education,
        name: 'Білім',
        colorValue: AppColors.education.toARGB32(),
        iconKey: 'school',
        createdAt: now,
      ),
      ExpenseCategory(
        id: entertainment,
        name: 'Ойын-сауық',
        colorValue: AppColors.entertainment.toARGB32(),
        iconKey: 'movie',
        createdAt: now,
      ),
      ExpenseCategory(
        id: travel,
        name: 'Саяхат',
        colorValue: AppColors.travel.toARGB32(),
        iconKey: 'flight',
        createdAt: now,
      ),
    ];
  }
}
