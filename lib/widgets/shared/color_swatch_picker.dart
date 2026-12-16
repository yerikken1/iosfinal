import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/app_spacing.dart';
import '../../core/theme/app_colors.dart';

/// A wrapping row of color circles; the selected one shows a check mark.
class ColorSwatchPicker extends StatelessWidget {
  const ColorSwatchPicker({
    super.key,
    required this.colors,
    required this.selectedValue,
    required this.onChanged,
  });

  final List<Color> colors;
  final int selectedValue;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        for (final color in colors)
          InkResponse(
            onTap: () => onChanged(color.toARGB32()),
            child: CircleAvatar(
              radius: AppConstants.swatchSize / 2,
              backgroundColor: color,
              child: color.toARGB32() == selectedValue
                  ? const Icon(Icons.check, color: AppColors.white)
                  : null,
            ),
          ),
      ],
    );
  }
}
