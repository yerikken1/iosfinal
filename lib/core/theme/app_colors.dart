import 'package:flutter/material.dart';

/// Brand and data colors: a black, red and white palette.
abstract final class AppColors {
  static const Color red = Color(0xFFD7142F);
  static const Color redBright = Color(0xFFFF5263);
  static const Color redTint = Color(0xFFFFE5E8);
  static const Color redShade = Color(0xFF45121A);
  static const Color wine = Color(0xFF8E0E1F);
  static const Color black = Color(0xFF111113);

  static const Color lightBackground = Color(0xFFF7F7F8);
  static const Color lightOutline = Color(0xFFE5E5E9);
  static const Color lightMuted = Color(0xFF66666F);

  static const Color darkBackground = Color(0xFF0B0B0D);
  static const Color darkSurface = Color(0xFF161619);
  static const Color darkOutline = Color(0xFF2A2A2F);
  static const Color darkMuted = Color(0xFFA2A2AC);

  static const Color white = Color(0xFFFFFFFF);
  static const Color whiteMuted = Color(0xCCFFFFFF);

  /// Thin edge and soft decoration drawn on top of a colored bank card.
  static const Color cardEdge = Color(0x24FFFFFF);
  static const Color cardGlow = Color(0x14FFFFFF);

  static const Color food = red;
  static const Color transport = Color(0xFF4B4B55);
  static const Color shopping = Color(0xFFFF6B75);
  static const Color education = wine;
  static const Color entertainment = Color(0xFF9B9BA5);
  static const Color travel = Color(0xFFC27C84);

  /// Colors offered when creating a card.
  static const List<Color> cardPalette = [
    red,
    black,
    wine,
    Color(0xFF3A3A43),
    Color(0xFFE83A4C),
    Color(0xFF5C1620),
    Color(0xFF6D6D77),
    Color(0xFFB3122A),
  ];

  /// Colors offered when creating a category: shades of red and gray.
  static const List<Color> categoryPalette = [
    red,
    wine,
    Color(0xFFFF6B75),
    Color(0xFFC27C84),
    Color(0xFF6E2A34),
    Color(0xFF4B4B55),
    Color(0xFF74747E),
    Color(0xFF9B9BA5),
  ];
}
