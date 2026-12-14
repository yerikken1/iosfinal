import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket/app.dart';
import 'package:pocket/data/storage/local_store.dart';

/// Pumps the whole app on a screen of [size] logical pixels.
Future<void> pumpApp(
  WidgetTester tester,
  LocalStore store, {
  Size size = const Size(360, 800),
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(PocketApp(store: store));
  await tester.pumpAndSettle();
}

/// Taps the bottom navigation destination with [label].
Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}
