import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket/core/constants/app_constants.dart';
import 'package:pocket/core/theme/app_theme.dart';
import 'package:pocket/models/bank_card.dart';
import 'package:pocket/widgets/cards/bank_card_view.dart';

final BankCard _card = BankCard(
  id: '1',
  cardName: 'Kaspi Gold',
  bankName: 'Kaspi',
  colorValue: 0xFFD7142F,
  currency: 'KZT',
  createdAt: DateTime(2026),
);

/// The card with lines [lineHeight] times their font size, as fonts on real
/// devices are not all as compact as the test one.
Future<double> pumpCard(
  WidgetTester tester, {
  required double lineHeight,
  Widget? trailing,
}) async {
  // The app's theme; the card takes its line height from the body text.
  final theme = AppTheme.light;
  await tester.pumpWidget(
    MaterialApp(
      theme: theme.copyWith(
        textTheme: theme.textTheme.copyWith(
          bodyMedium: theme.textTheme.bodyMedium!.copyWith(height: lineHeight),
        ),
      ),
      home: Material(
        child: ListView(
          children: [
            BankCardView(
              card: _card,
              caption: 'Баланс',
              amount: '354 000 ₸',
              detail: '≈ 737,50 \$ · 590 €',
              trailing: trailing,
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return tester.getSize(find.byType(BankCardView)).height;
}

void main() {
  final menu = PopupMenuButton<int>(itemBuilder: (_) => const []);

  testWidgets('the card keeps its usual height when the text fits', (
    tester,
  ) async {
    final height = await pumpCard(tester, lineHeight: 1.2, trailing: menu);

    expect(height, AppConstants.bankCardHeight);
  });

  testWidgets('the card grows instead of overflowing with taller text', (
    tester,
  ) async {
    final inList = await pumpCard(tester, lineHeight: 1.6, trailing: menu);
    expect(tester.takeException(), isNull);
    expect(inList, greaterThan(AppConstants.bankCardHeight));

    // The same height without the menu, so the Hero flight between the list
    // and the detail screen never squeezes either of them.
    final onDetail = await pumpCard(tester, lineHeight: 1.6);
    expect(tester.takeException(), isNull);
    expect(onDetail, inList);
  });
}
