import 'package:flutter_test/flutter_test.dart';
import 'package:pecunia/util/ext_double.dart';

void main() {
  group('DoubleExtension.formatCurrency', () {
    test('omits signs when the displayed amount is zero', () {
      expect(0.0.formatCurrency(r'$', sign: '−'), r'$0.00');
      expect(0.1.formatCurrency('€', roundUp: true, sign: '+'), '€0');
      expect((-0.001).formatCurrency('₴'), '0.00 ₴');
    });

    test('formats prefix symbols (USD, EUR, GBP) before number', () {
      expect(1234.5.formatCurrency(r'$'), r'$1 234.50');
      expect(99.0.formatCurrency('€', roundUp: true), '€99');
      expect((-42.25).formatCurrency('£'), '-£42.25');
    });

    test('formats suffix symbols after number', () {
      expect(1500.0.formatCurrency('₽', roundUp: true), '1 500 ₽');
      expect((-25.5).formatCurrency('Kč'), '-25.50 Kč');
    });

    test('handles null or empty symbol', () {
      expect(100.0.formatCurrency(null, roundUp: true), '100');
      expect(100.0.formatCurrency(''), '100.00');
    });

    test('respects symbolPrefix: false and explicit sign', () {
      expect(
        10.0.formatCurrency(r'$', roundUp: true, symbolPrefix: false),
        r'10 $',
      );
      expect(50.0.formatCurrency('€', roundUp: true, sign: '+'), '+€50');
      expect(50.0.formatCurrency('₽', roundUp: true, sign: '−'), '−50 ₽');
    });
  });
}
