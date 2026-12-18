import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/rates_provider.dart';

/// Shown in place of figures that need a rate which was never downloaded.
class RatesNeeded extends StatelessWidget {
  const RatesNeeded({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            Text(AppStrings.ratesMissing, textAlign: TextAlign.center),
            TextButton.icon(
              onPressed: () => context.read<RatesProvider>().updateQuietly(),
              icon: const Icon(Icons.refresh),
              label: Text(AppStrings.retry),
            ),
          ],
        ),
      ),
    );
  }
}
