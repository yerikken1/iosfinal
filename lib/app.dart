import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'providers/finance_provider.dart';
import 'providers/rates_provider.dart';
import 'providers/stats_controller.dart';
import 'providers/theme_controller.dart';
import 'routing/app_routes.dart';
import 'services/exchange_rate_service.dart';
import 'services/local_store.dart';

/// The root widget: provides the shared state, the themes and the shell.
class PocketApp extends StatelessWidget {
  const PocketApp({super.key, required this.store, this.ratesService});

  final LocalStore store;

  /// Replaced in tests; the real service is created when this is null.
  final ExchangeRateService? ratesService;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FinanceProvider(store)),
        ChangeNotifierProvider(create: (_) => StatsController(store)),
        ChangeNotifierProvider(create: (_) => ThemeController(store)),
        ChangeNotifierProvider(
          create: (_) => RatesProvider(ratesService ?? ExchangeRateService()),
        ),
      ],
      child: Consumer<ThemeController>(
        builder: (context, theme, _) => MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: theme.mode,
          onGenerateInitialRoutes: AppRoutes.onGenerateInitialRoutes,
          onGenerateRoute: AppRoutes.onGenerateRoute,
          onUnknownRoute: AppRoutes.onUnknownRoute,
        ),
      ),
    );
  }
}
