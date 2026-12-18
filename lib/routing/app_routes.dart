import 'package:flutter/material.dart';

import '../screens/cards/card_link_screen.dart';
import '../screens/not_found/not_found_screen.dart';
import '../screens/shell/app_shell.dart';

/// The named routes behind the deep links, e.g. `pocket://app/card/<id>`.
///
/// Flutter hands a link to the navigator as a route name made of the link's
/// path only, so `pocket://app/card/42` arrives here as `/card/42`.
abstract final class AppRoutes {
  static const String scheme = 'pocket';
  static const String host = 'app';

  /// The route name of a card's detail screen.
  static String cardRoute(String cardId) =>
      '/card/${Uri.encodeComponent(cardId)}';

  /// The full link that opens a card's detail screen from outside the app.
  static String cardLink(String cardId) => Uri(
    scheme: scheme,
    host: host,
    pathSegments: ['card', cardId],
  ).toString();

  /// The card id inside a `/card/<id>` route name; null for any other name.
  static String? cardIdOf(String? routeName) {
    if (routeName == null) {
      return null;
    }
    final Uri uri;
    try {
      uri = Uri.parse(routeName);
    } on FormatException {
      return null;
    }
    final segments = uri.pathSegments;
    if (segments.length == 2 && segments.first == 'card') {
      return segments.last.isEmpty ? null : segments.last;
    }
    return null;
  }

  /// The screen behind a route name; null for names the app does not know.
  ///
  /// The app has no `home`: `/` is the shell, so the launch routes below can
  /// stack a linked screen on top of it.
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    if (settings.name == Navigator.defaultRouteName) {
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => const AppShell(),
      );
    }
    final cardId = cardIdOf(settings.name);
    if (cardId == null) {
      return null;
    }
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => CardLinkScreen(cardId: cardId),
    );
  }

  /// Any link the app cannot open ends on a "not found" page, never a crash.
  static Route<dynamic> onUnknownRoute(RouteSettings settings) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => const NotFoundScreen(),
    );
  }

  /// The routes shown at launch: the shell, plus the linked screen on top
  /// when the app was started by a link. An unknown link just opens the shell.
  static List<Route<dynamic>> onGenerateInitialRoutes(String initialRoute) {
    final shell = onGenerateRoute(
      const RouteSettings(name: Navigator.defaultRouteName),
    )!;
    final linked = cardIdOf(initialRoute) == null
        ? null
        : onGenerateRoute(RouteSettings(name: initialRoute));
    return [shell, ?linked];
  }
}
