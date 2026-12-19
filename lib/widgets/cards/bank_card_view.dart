import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/bank_card.dart';

/// A card drawn as a gradient tile with its name, bank and a caption line.
class BankCardView extends StatelessWidget {
  const BankCardView({
    super.key,
    required this.card,
    required this.caption,
    required this.amount,
    this.detail,
    this.trailing,
  });

  final BankCard card;

  /// Small text above the amount, e.g. which period it covers.
  final String caption;
  final String amount;

  /// Optional small line under the amount.
  final String? detail;

  /// Optional widget in the top-right corner, such as a menu button.
  final Widget? trailing;

  static Color _darken(Color color) {
    final hsl = HSLColor.fromColor(color);
    return hsl.withLightness((hsl.lightness - 0.2).clamp(0.0, 1.0)).toColor();
  }

  @override
  Widget build(BuildContext context) {
    // The card grows with the system font size, so large text still fits.
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;

    // A minimum, not a fixed height: fonts differ between devices, and the
    // card must grow with its lines instead of overflowing.
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: AppConstants.bankCardHeight * math.max(1, textScale),
      ),
      child: Card(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(AppConstants.cardRadius),
          ),
          side: BorderSide(color: AppColors.cardEdge),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [card.color, _darken(card.color)],
            ),
          ),
          child: Stack(
            // The minimum height reaches the content through the stack.
            fit: StackFit.passthrough,
            children: [
              const Positioned(
                right: -36,
                top: -64,
                child: CircleAvatar(
                  radius: 90,
                  backgroundColor: AppColors.cardGlow,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: _details(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The name at the top and the figures at the bottom.
  Widget _details() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // As tall as the menu button even without one, so the list and the
        // detail screen draw the card at the same height.
        ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: kMinInteractiveDimension,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      card.cardName,
                      style: AppTextStyles.onCardTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (card.bankName.isNotEmpty)
                      Text(
                        card.bankName,
                        style: AppTextStyles.onCardCaption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              Text(card.currency, style: AppTextStyles.onCardCaption),
              ?trailing,
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(caption, style: AppTextStyles.onCardCaption),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(amount, style: AppTextStyles.onCardAmount),
            ),
            if (detail != null)
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(detail!, style: AppTextStyles.onCardCaption),
              ),
          ],
        ),
      ],
    );
  }
}
