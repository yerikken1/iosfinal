import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_strings.dart';
import '../../core/constants/currencies.dart';
import '../../core/utils/formatters.dart';
import '../../models/bank_card.dart';
import '../../providers/finance_provider.dart';
import '../../providers/rates_provider.dart';
import '../../services/analytics_service.dart';
import 'bank_card_view.dart';

/// A [BankCardView] with the card's balance: income minus expenses, in the
/// card's currency and then in the other account currencies.
class BalanceCardView extends StatelessWidget {
  const BalanceCardView({super.key, required this.card, this.trailing});

  final BankCard card;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final finance = context.watch<FinanceProvider>();
    final converter = context.watch<RatesProvider>().converter;
    final records = finance.entriesForCard(card.id);

    String? balanceIn(String code) {
      final converted = converter.convertAll(records, code, finance.currencyOf);
      return converted == null
          ? null
          : formatMoney(AnalyticsService.net(converted), currency: code);
    }

    final main = balanceIn(card.currency);
    final others = [
      for (final code in Currency.withAccountCodes(card.currency))
        if (code != card.currency) ?balanceIn(code),
    ];

    return BankCardView(
      card: card,
      caption: AppStrings.balance,
      amount: main ?? '—',
      // Without a rate, what was entered is still worth showing.
      detail: main == null
          ? formatTotals(
              AnalyticsService.netByCurrency(records, finance.currencyOf),
            )
          : others.isEmpty
          ? null
          : '≈ ${others.join(' · ')}',
      trailing: trailing,
    );
  }
}
