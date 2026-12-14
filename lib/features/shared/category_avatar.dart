import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/expense_category.dart';

/// A category icon in a circle filled with the category color.
class CategoryAvatar extends StatelessWidget {
  const CategoryAvatar({super.key, required this.category, this.size});

  final ExpenseCategory category;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final diameter = size ?? AppConstants.tileIconSize;

    return CircleAvatar(
      radius: diameter / 2,
      backgroundColor: category.color,
      child: Icon(category.icon, color: AppColors.white, size: diameter * 0.5),
    );
  }
}
