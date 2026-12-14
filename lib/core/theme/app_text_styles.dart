import 'package:flutter/painting.dart';

import 'app_colors.dart';

/// Named text styles. None sets a color, so they follow light and dark themes
/// unless they sit on a colored gradient.
abstract final class AppTextStyles {
  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  static const TextStyle sectionTitle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
  );
  static const TextStyle tileTitle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
  );
  static const TextStyle caption = TextStyle(fontSize: 12);
  static const TextStyle amount = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    fontFeatures: _tabular,
  );
  static const TextStyle bigAmount = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w800,
    fontFeatures: _tabular,
  );

  static const TextStyle onCardTitle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.white,
  );
  static const TextStyle onCardCaption = TextStyle(
    fontSize: 13,
    color: AppColors.whiteMuted,
  );
  static const TextStyle onCardAmount = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w800,
    color: AppColors.white,
    fontFeatures: _tabular,
  );
}
