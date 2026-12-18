import '../core/theme/app_colors.dart';
import 'expense_category.dart';

/// The categories created on the very first launch.
abstract final class DefaultCategories {
  static const String food = 'category-food';
  static const String transport = 'category-transport';
  static const String shopping = 'category-shopping';
  static const String education = 'category-education';
  static const String entertainment = 'category-entertainment';
  static const String travel = 'category-travel';

  /// Gives a saved built-in category the current palette color, so data from
  /// an older version matches the rest of the app. Others are left as they are.
  static ExpenseCategory withCurrentColor(ExpenseCategory saved) {
    for (final category in create()) {
      if (category.id == saved.id) {
        return ExpenseCategory(
          id: saved.id,
          name: saved.name,
          colorValue: category.colorValue,
          iconKey: saved.iconKey,
          createdAt: saved.createdAt,
        );
      }
    }
    return saved;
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
