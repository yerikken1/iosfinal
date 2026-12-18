import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_strings.dart';
import '../../providers/rates_provider.dart';
import '../../services/exchange_rate_service.dart';
import '../../widgets/rates/rates_list.dart';
import '../../widgets/shared/content_width.dart';
import '../../widgets/shared/empty_state.dart';

/// Currency rates from the internet: loading, the list, or an error with Retry.
class RatesScreen extends StatelessWidget {
  const RatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RatesProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.tabRates)),
      body: switch (provider.status) {
        RatesStatus.loading => const Center(child: CircularProgressIndicator()),
        RatesStatus.success => ContentWidth(
          child: RatesList(
            rates: provider.rates,
            onRefresh: () => context.read<RatesProvider>().refresh(),
          ),
        ),
        RatesStatus.error => EmptyState(
          icon: provider.error == RatesError.noInternet
              ? Icons.wifi_off
              : Icons.cloud_off,
          title: switch (provider.error) {
            RatesError.noInternet => AppStrings.ratesNoInternet,
            RatesError.timeout => AppStrings.ratesTimeout,
            RatesError.invalidKey => AppStrings.ratesInvalidKey,
            _ => AppStrings.ratesServerError,
          },
          message: AppStrings.ratesErrorHint,
          action: FilledButton.icon(
            onPressed: () => context.read<RatesProvider>().load(),
            icon: const Icon(Icons.refresh),
            label: const Text(AppStrings.retry),
          ),
        ),
      },
    );
  }
}
