import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'data/storage/local_store.dart';
import 'features/shell/app_shell.dart';
import 'providers/finance_provider.dart';
import 'providers/stats_controller.dart';
import 'providers/theme_controller.dart';

/// The root widget: provides the shared state, the themes and the shell.
class PocketApp extends StatelessWidget {
  const PocketApp({super.key, required this.store});

  final LocalStore store;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FinanceProvider(store)),
        ChangeNotifierProvider(create: (_) => StatsController(store)),
        ChangeNotifierProvider(create: (_) => ThemeController(store)),
      ],
      child: Consumer<ThemeController>(
        builder: (context, theme, _) => MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: theme.mode,
          home: const AppShell(),
        ),
      ),
    );
  }
}
