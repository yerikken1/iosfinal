/// App-wide constants that are not spacing, colors or text.
abstract final class AppConstants {
  static const String appName = 'Pocket';

  /// Currency preselected for every new card.
  static const String defaultCurrency = 'KZT';

  /// Shown instead of a currency symbol when an expense's card is gone.
  static const String unknownCurrency = '?';

  /// Largest amount a single expense may have, in any currency.
  static const double maxAmount = 999999999999.99;

  /// Width at which screens switch to a wider layout.
  static const double tabletBreakpoint = 600;

  /// Content never grows wider than this on large screens.
  static const double maxContentWidth = 960;

  static const double cardRadius = 20;

  /// Corner radius of text fields and buttons.
  static const double controlRadius = 14;

  static const double tileIconSize = 44;

  /// An expense amount shrinks to fit this width instead of squeezing the title.
  static const double tileAmountMaxWidth = 150;
  static const double swatchSize = 40;
  static const double emptyStateIconSize = 56;

  static const double bankCardHeight = 150;
  static const double donutHeight = 260;
  static const double donutRadius = 56;
  static const double donutTouchedRadius = 66;
  static const double donutCenterSpace = 64;
  static const double barChartHeight = 190;

  /// How many months the per-card bar chart shows.
  static const int barChartMonths = 6;

  /// Bottom padding that keeps the last list item clear of the floating button.
  static const double fabClearance = 96;

  static const int maxCardNameLength = 24;
  static const int maxBankNameLength = 24;
  static const int maxCategoryNameLength = 20;
}
