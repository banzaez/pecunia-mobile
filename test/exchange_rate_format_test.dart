import 'package:flutter_test/flutter_test.dart';
import 'package:pecunia/util/exchange_rate_format.dart';

void main() {
  group('formatExchangeRate', () {
    test('formats invalid and non-positive values as 1', () {
      expect(formatExchangeRate(0), '1');
      expect(formatExchangeRate(-5), '1');
      expect(formatExchangeRate(double.nan), '1');
      expect(formatExchangeRate(double.infinity), '1');
    });

    test('formats >= 100 with 2 decimals', () {
      expect(formatExchangeRate(152.346), '152.35');
      expect(formatExchangeRate(495.0), '495.00');
    });

    test('formats medium rates (>= 0.01) keeping at least 2 decimals', () {
      expect(formatExchangeRate(0.9), '0.90');
      expect(formatExchangeRate(1.0), '1.00');
      expect(formatExchangeRate(1.087), '1.087');
      expect(formatExchangeRate(0.0105), '0.0105');
    });

    test('formats small and tiny rates without rounding to 0.00', () {
      expect(formatExchangeRate(0.002), '0.002');
      expect(formatExchangeRate(0.0065789), '0.0065789');
      expect(formatExchangeRate(0.0000034), '0.0000034');
      expect(formatExchangeRate(0.0000000042), '0.0000000042');
    });
  });

  group('formatExchangeRateInput', () {
    test('formats without scientific notation and strips trailing zeros', () {
      expect(formatExchangeRateInput(0), '');
      expect(formatExchangeRateInput(-1), '');
      expect(formatExchangeRateInput(double.nan), '');
      expect(formatExchangeRateInput(1.0), '1');
      expect(formatExchangeRateInput(0.9), '0.9');
      expect(formatExchangeRateInput(0.002), '0.002');
      expect(formatExchangeRateInput(0.0000034), '0.0000034');
    });
  });
}
