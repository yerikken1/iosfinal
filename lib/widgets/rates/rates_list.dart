import 'package:flutter/material.dart';

import '../../core/constants/app_spacing.dart';
import '../../core/constants/app_strings.dart';
import '../../core/constants/currencies.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../models/exchange_rate.dart';

/// The downloaded rates as a list that can be pulled down to refresh.
class RatesList extends StatelessWidget {
  const RatesList({super.key, required this.rates, required this.onRefresh});

  final List<ExchangeRate> rates;
  final RefreshCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        // A short list must still scroll, otherwise it cannot be pulled.
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: rates.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
        itemBuilder: (context, index) {
          if (index == rates.length) {
            return Text(
              AppStrings.ratesSource,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            );
          }
          final rate = rates[index];
          return Card(
            child: ListTile(
              title: Text('1 ${rate.code}'),
              subtitle: Text(AppStrings.currencyName(rate.code)),
              trailing: Text(
                formatMoney(
                  rate.tengePerUnit,
                  currency: Currency.all.first.code,
                ),
                style: AppTextStyles.amount,
              ),
            ),
          );
        },
      ),
    );
  }
}
