import 'package:flutter_test/flutter_test.dart';
import 'package:pocket/core/utils/formatters.dart';

void main() {
  group('formatMoney', () {
    test('groups thousands and drops a zero fraction', () {
      expect(formatMoney(1234567), '1 234 567 ₸');
      expect(formatMoney(0), '0 ₸');
    });

    test('shows a decimal comma only when needed', () {
      expect(formatMoney(1234.5), '1 234,50 ₸');
    });

    test('uses the symbol of the given currency', () {
      expect(formatMoney(40, currency: 'USD'), '40 \$');
      expect(formatMoney(40, currency: 'XYZ'), '40 XYZ');
    });
  });

  test('formatTotals joins one amount per currency', () {
    expect(formatTotals({'KZT': 5000, 'USD': 40}), '5 000 ₸ · 40 \$');
    expect(formatTotals({}), '0 ₸');
  });

  test('formatPercent uses a decimal comma and drops a zero fraction', () {
    expect(formatPercent(33.333), '33,3%');
    expect(formatPercent(50), '50%');
  });

  test('formatDate and formatMonthYear use Kazakh month names', () {
    expect(formatDate(DateTime(2026, 10, 9)), '9 қазан 2026');
    expect(formatMonthYear(DateTime(2026, 10)), 'Қазан 2026');
    expect(formatMonthShort(DateTime(2026, 10)), 'қаз');
  });

  test('parseAmount accepts commas, dots and spaces', () {
    expect(parseAmount('12 500,50'), 12500.5);
    expect(parseAmount('3.5'), 3.5);
    expect(parseAmount('abc'), isNull);
    expect(parseAmount(''), isNull);
  });

  test('generateId returns a different id each time', () {
    expect({for (var i = 0; i < 100; i++) generateId()}.length, 100);
  });
}
