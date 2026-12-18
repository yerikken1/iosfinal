import 'package:flutter/material.dart';

import 'category_icons.dart';
import 'entry_kind.dart';

/// A kind of spending or of income, shared by every card.
class ExpenseCategory {
  const ExpenseCategory({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.createdAt,
    this.iconKey = CategoryIcons.fallbackKey,
    this.kind = EntryKind.expense,
  });

  factory ExpenseCategory.fromJson(Map<String, dynamic> json) {
    return ExpenseCategory(
      id: json['id'] as String,
      name: json['name'] as String,
      colorValue: json['colorValue'] as int,
      iconKey: json['iconKey'] as String? ?? CategoryIcons.fallbackKey,
      createdAt: DateTime.parse(json['createdAt'] as String),
      kind: EntryKind.fromName(json['kind']),
    );
  }

  final String id;
  final String name;
  final int colorValue;
  final String iconKey;
  final DateTime createdAt;
  final EntryKind kind;

  Color get color => Color(colorValue);

  IconData get icon => CategoryIcons.of(iconKey);

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'colorValue': colorValue,
    'iconKey': iconKey,
    'createdAt': createdAt.toIso8601String(),
    'kind': kind.name,
  };
}
