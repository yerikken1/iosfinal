import 'package:flutter/material.dart';

/// Brand and data colors; text and surface colors come from the theme.
abstract final class AppColors {
  static const Color seed = Color(0xFF00695C);

  static const Color lightBackground = Color(0xFFF5F7F6);
  static const Color darkBackground = Color(0xFF101514);

  static const Color white = Color(0xFFFFFFFF);
  static const Color whiteMuted = Color(0xCCFFFFFF);

  static const Color food = Color(0xFFEF6C00);
  static const Color transport = Color(0xFF1565C0);
  static const Color shopping = Color(0xFF8E24AA);
  static const Color education = Color(0xFF00897B);
  static const Color entertainment = Color(0xFFD81B60);
  static const Color travel = Color(0xFF6D4C41);

  /// Colors offered when creating a card.
  static const List<Color> cardPalette = [
    Color(0xFF00897B),
    Color(0xFF5C6BC0),
    Color(0xFFE53935),
    Color(0xFFFB8C00),
    Color(0xFF8E24AA),
    Color(0xFF1E88E5),
    Color(0xFF43A047),
    Color(0xFF455A64),
  ];

  /// Colors offered when creating a category; all stay distinct in a chart.
  static const List<Color> categoryPalette = [
    Color(0xFFC62828),
    Color(0xFF283593),
    Color(0xFF2E7D32),
    Color(0xFFF9A825),
    Color(0xFF00838F),
    Color(0xFFAD1457),
    Color(0xFF4E342E),
    Color(0xFF546E7A),
  ];
}
