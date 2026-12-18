import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../constants/app_spacing.dart';
import 'app_colors.dart';

/// Builds the light and dark Material 3 themes used by the app.
abstract final class AppTheme {
  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static ColorScheme _colors(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    // The monochrome scheme keeps every gray neutral; red is added on top.
    return ColorScheme.fromSeed(
      seedColor: AppColors.red,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.monochrome,
    ).copyWith(
      primary: isDark ? AppColors.redBright : AppColors.red,
      onPrimary: isDark ? AppColors.black : AppColors.white,
      // The large total banners: black by day, deep red by night.
      primaryContainer: isDark ? AppColors.wine : AppColors.black,
      onPrimaryContainer: AppColors.white,
      secondaryContainer: isDark ? AppColors.redShade : AppColors.redTint,
      onSecondaryContainer: isDark ? AppColors.redTint : AppColors.wine,
      surface: isDark ? AppColors.darkSurface : AppColors.white,
      onSurface: isDark ? AppColors.white : AppColors.black,
      onSurfaceVariant: isDark ? AppColors.darkMuted : AppColors.lightMuted,
      outlineVariant: isDark ? AppColors.darkOutline : AppColors.lightOutline,
    );
  }

  static ThemeData _build(Brightness brightness) {
    final scheme = _colors(brightness);
    final background = brightness == Brightness.dark
        ? AppColors.darkBackground
        : AppColors.lightBackground;
    final outline = BorderSide(color: scheme.outlineVariant);
    // Carries the platform font, which a bare TextStyle would lose.
    final titleStyle = ThemeData(colorScheme: scheme).textTheme.titleLarge!;
    const controlRadius = BorderRadius.all(
      Radius.circular(AppConstants.controlRadius),
    );

    OutlineInputBorder inputBorder(BorderSide side) =>
        OutlineInputBorder(borderRadius: controlRadius, borderSide: side);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: titleStyle.copyWith(
          color: scheme.onSurface,
          fontSize: 24,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.4,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: scheme.secondaryContainer,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scheme.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => TextStyle(
            // Small enough for «Операциялар» to stay on one line among five.
            fontSize: 10.5,
            letterSpacing: 0,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? scheme.onSurface
                : scheme.onSurfaceVariant,
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(
            Radius.circular(AppConstants.cardRadius),
          ),
          side: outline,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 2,
        shape: const StadiumBorder(),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        border: inputBorder(outline),
        enabledBorder: inputBorder(outline),
        focusedBorder: inputBorder(BorderSide(color: scheme.primary, width: 2)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: const RoundedRectangleBorder(borderRadius: controlRadius),
        ),
      ),
      chipTheme: ChipThemeData(
        side: outline,
        shape: const StadiumBorder(),
        selectedColor: scheme.secondaryContainer,
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        insetPadding: EdgeInsets.all(AppSpacing.lg),
      ),
    );
  }
}
