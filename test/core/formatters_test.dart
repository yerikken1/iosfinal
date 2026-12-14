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

  test('parseAmount accepts plain decimals with comma, dot and spaces', () {
    expect(parseAmount('12 500,50'), 12500.5);
    expect(parseAmount('3.5'), 3.5);
    expect(parseAmount('.5'), 0.5);
    expect(parseAmount('5.'), 5);
  });

  test('parseAmount rounds half up to 2 decimals', () {
    expect(parseAmount('10.999'), 11);
    expect(parseAmount('1.005'), 1.01);
    expect(parseAmount('2.675'), 2.68);
  });

  test('parseAmount rejects non-plain, non-positive and too large input', () {
    for (final bad in [
      'NaN',
      'Infinity',
      '1e5',
      '1e308',
      '+5',
      '-5',
      '0',
      '0,004',
      '',
      ' ',
      'abc',
      '1.234,56',
      '1,234.56',
      '1_000',
    ]) {
      expect(parseAmount(bad), isNull, reason: bad);
    }
    expect(parseAmount('999999999999,99'), 999999999999.99);
    expect(parseAmount('1000000000000'), isNull);
  });

  test('isAmountTooLarge is true only for plain decimals above the limit', () {
    expect(isAmountTooLarge('1000000000000'), isTrue);
    expect(isAmountTooLarge('999999999999,99'), isFalse);
    expect(isAmountTooLarge('abc'), isFalse);
    expect(isAmountTooLarge('NaN'), isFalse);
  });

  test('formatMoney shows no minus for a value that rounds to zero', () {
    expect(formatMoney(-0.001), '0\u00A0₸');
    expect(formatMoney(-5), '-5\u00A0₸');
  });

  test('parseRate accepts plain decimals up to 6 decimals', () {
    expect(parseRate('0,002'), 0.002);
    expect(parseRate('470.5'), 470.5);
    expect(parseRate(' 1 000 '), 1000);
    expect(parseRate('0.000001'), 0.000001);
    expect(parseRate('1000000'), 1000000);
  });

  test('parseRate rejects zero, huge, exponent and over-precise input', () {
    for (final bad in [
      '0',
      '0,0',
      '',
      'abc',
      '1e3',
      '-2',
      'NaN',
      '1000001',
      '0.0000001',
    ]) {
      expect(parseRate(bad), isNull, reason: bad);
    }
  });

  test('convertAmount multiplies by the rate and rounds half up to cents', () {
    expect(convertAmount(1000, 0.002), 2);
    expect(convertAmount(250.5, 0.002), 0.5);
    expect(convertAmount(0.01, 0.5), 0.01);
    expect(convertAmount(100, 470.55), 47055);
  });

  test('sumMoney adds in whole cents', () {
    expect(sumMoney([0.1, 0.2]), 0.3);
    expect(sumMoney([for (var i = 0; i < 10; i++) 0.1]), 1.0);
    expect(sumMoney(const []), 0);
  });

  test('generateId ids increase, so later ids sort after earlier ones', () {
    final ids = [for (var i = 0; i < 200; i++) generateId()];

    for (var i = 1; i < ids.length; i++) {
      expect(ids[i].compareTo(ids[i - 1]), greaterThan(0), reason: '$i');
    }
  });

  test('generateId returns a different id each time', () {
    expect({for (var i = 0; i < 100; i++) generateId()}.length, 100);
  });
}
