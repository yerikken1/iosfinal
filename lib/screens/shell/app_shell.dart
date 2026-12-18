import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_strings.dart';
import '../../providers/finance_provider.dart';
import '../../providers/locale_controller.dart';
import '../../providers/rates_provider.dart';
import '../../widgets/shared/expenses_badge.dart';
import '../rates/rates_screen.dart';
import '../cards/cards_screen.dart';
import '../expenses/expenses_screen.dart';
import '../settings/settings_screen.dart';
import '../statistics/statistics_screen.dart';

/// The main frame: a bottom navigation bar that switches between the tabs.
///
/// An [IndexedStack] keeps every tab alive, so filters survive tab switches.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const int _ratesTab = 3;

  int _index = 0;

  void _select(int index) {
    // The rates are downloaded when their tab is opened for the first time.
    if (index == _ratesTab) {
      context.read<RatesProvider>().loadIfNeeded();
    }
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final language = context.watch<LocaleController>().language;
    // Cards show their balance in other currencies, so the rates are needed
    // as soon as there is a card.
    if (context.select<FinanceProvider, bool>((f) => f.cards.isNotEmpty)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<RatesProvider>().updateOnce();
        }
      });
    }

    return Scaffold(
      // The key rebuilds every tab in the new language, const widgets too.
      body: KeyedSubtree(
        key: ValueKey(language),
        child: IndexedStack(
          index: _index,
          children: [
            const CardsScreen(),
            const ExpensesScreen(),
            const StatisticsScreen(),
            // Built only while open: its loading spinner must not run unseen.
            // Nothing is lost, the rates live in RatesProvider.
            if (_index == _ratesTab) const RatesScreen() else const SizedBox(),
            const SettingsScreen(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.credit_card_outlined),
            selectedIcon: const Icon(Icons.credit_card),
            label: AppStrings.tabCards,
          ),
          NavigationDestination(
            icon: const ExpensesBadge(child: Icon(Icons.receipt_long_outlined)),
            selectedIcon: const ExpensesBadge(child: Icon(Icons.receipt_long)),
            label: AppStrings.tabOperations,
          ),
          NavigationDestination(
            icon: const Icon(Icons.pie_chart_outline),
            selectedIcon: const Icon(Icons.pie_chart),
            label: AppStrings.tabStatistics,
          ),
          NavigationDestination(
            icon: const Icon(Icons.currency_exchange),
            label: AppStrings.tabRates,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: AppStrings.tabSettings,
          ),
        ],
      ),
    );
  }
}
