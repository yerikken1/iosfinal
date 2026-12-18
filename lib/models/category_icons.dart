import 'package:flutter/material.dart';

/// The icons a category can use, keyed by the string that gets saved.
///
/// Only the key is persisted; storing raw code points would break icon
/// tree-shaking in release builds.
abstract final class CategoryIcons {
  static const String fallbackKey = 'category';

  static const Map<String, IconData> all = {
    'restaurant': Icons.restaurant,
    'bus': Icons.directions_bus,
    'shopping': Icons.shopping_bag,
    'school': Icons.school,
    'movie': Icons.movie,
    'flight': Icons.flight,
    'receipt': Icons.receipt_long,
    'health': Icons.favorite,
    'home': Icons.home,
    'pets': Icons.pets,
    'gift': Icons.card_giftcard,
    'work': Icons.work,
    'transfer': Icons.swap_horiz,
    'savings': Icons.savings,
    fallbackKey: Icons.category,
  };

  /// The icon for [key], or a generic one when the key is unknown.
  static IconData of(String key) => all[key] ?? Icons.category;
}
