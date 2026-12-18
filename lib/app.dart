import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'models/app_language.dart';
import 'providers/api_key_controller.dart';
import 'providers/finance_provider.dart';
import 'providers/locale_controller.dart';
import 'providers/rates_provider.dart';
import 'providers/stats_controller.dart';
import 'providers/theme_controller.dart';
import 'routing/app_routes.dart';
import 'services/exchange_rate_service.dart';
import 'services/local_store.dart';
import 'services/token_store.dart';

/// The root widget: provides the shared state, the themes and the shell.
class PocketApp extends StatelessWidget {
  const PocketApp({
    super.key,
    required this.store,
    this.ratesService,
    this.tokenStore,
  });

  final LocalStore store;

  /// Replaced in tests; the real service is created when this is null.
  final ExchangeRateService? ratesService;

  /// Encrypted storage for the API key; replaced in tests.
  final TokenStore? tokenStore;

  @override
  Widget build(BuildContext context) {
    final tokens = tokenStore ?? SecureTokenStore();
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FinanceProvider(store)),
        ChangeNotifierProvider(create: (_) => StatsController(store)),
        ChangeNotifierProvider(create: (_) => ThemeController(store)),
        // Not lazy: the language must be set before the first screen.
        ChangeNotifierProvider(
          lazy: false,
          create: (_) => LocaleController(store),
        ),
        ChangeNotifierProvider(create: (_) => ApiKeyController(tokens)),
        ChangeNotifierProvider(
          create: (_) => RatesProvider(
            ratesService ?? ExchangeRateService(tokens: tokens),
            store,
          ),
        ),
      ],
      child: Consumer2<ThemeController, LocaleController>(
        builder: (context, theme, locale, _) => MaterialApp(
          // The date pickers and other Material texts follow the language.
          locale: Locale(locale.language.name),
          supportedLocales: [
            for (final language in AppLanguage.values) Locale(language.name),
          ],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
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
