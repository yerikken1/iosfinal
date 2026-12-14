import 'package:flutter/material.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/formatters.dart';

/// Shows a month with arrows to move to the previous or next one.
class MonthSwitcher extends StatelessWidget {
  const MonthSwitcher({
    super.key,
    required this.month,
    required this.onPrevious,
    required this.onNext,
  });

  final DateTime month;
  final VoidCallback onPrevious;

  /// Null disables the forward arrow, e.g. at the current month.
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: onPrevious,
          tooltip: AppStrings.previousMonth,
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Text(
            formatMonthYear(month),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          onPressed: onNext,
          tooltip: AppStrings.nextMonth,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}
