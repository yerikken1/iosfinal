import 'package:flutter/material.dart';

import 'category_icons.dart';

/// A kind of spending, shared by every card.
class ExpenseCategory {
  const ExpenseCategory({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.createdAt,
    this.iconKey = CategoryIcons.fallbackKey,
  });

  factory ExpenseCategory.fromJson(Map<String, dynamic> json) {
    return ExpenseCategory(
      id: json['id'] as String,
      name: json['name'] as String,
      colorValue: json['colorValue'] as int,
      iconKey: json['iconKey'] as String? ?? CategoryIcons.fallbackKey,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  final String id;
  final String name;
  final int colorValue;
  final String iconKey;
  final DateTime createdAt;

  Color get color => Color(colorValue);

  IconData get icon => CategoryIcons.of(iconKey);

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'colorValue': colorValue,
    'iconKey': iconKey,
    'createdAt': createdAt.toIso8601String(),
  };
}
