import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:pocket/core/constants/app_strings.dart';
import 'package:pocket/features/cards/card_detail_screen.dart';
import 'package:pocket/features/cards/widgets/monthly_bar_chart.dart';
import 'package:pocket/providers/finance_provider.dart';

import '../support/fixtures.dart';
import '../support/pump_app.dart';

void main() {
  const sizes = [Size(360, 800), Size(1024, 768)];

  for (final size in sizes) {
    final label = '${size.width.toInt()}x${size.height.toInt()}';

    testWidgets('every tab renders without overflow at $label', (tester) async {
      final store = await createStore();
      SpecExample(FinanceProvider(store), date: DateTime.now());
      await pumpApp(tester, store, size: size);

      for (final tab in [
        AppStrings.tabCards,
        AppStrings.tabExpenses,
        AppStrings.tabStatistics,
        AppStrings.tabSettings,
      ]) {
        await openTab(tester, tab);
        expect(tester.takeException(), isNull, reason: tab);
      }
    });

    testWidgets('card detail shows only its own card at $label', (
      tester,
    ) async {
      final store = await createStore();
      SpecExample(FinanceProvider(store), date: DateTime.now());
      await pumpApp(tester, store, size: size);

      await tester.tap(find.text('Kaspi Gold').first);
      await tester.pumpAndSettle();

      expect(find.byType(CardDetailScreen), findsOneWidget);
      expect(find.byType(MonthlyBarChart), findsOneWidget);
      expect(find.text('Тамақ'), findsWidgets);
      expect(find.text('Саяхат'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
