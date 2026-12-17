import 'package:flutter_test/flutter_test.dart';
import 'package:pecunia/util/amount_expression_parser.dart';

void main() {
  group('AmountExpressionParser', () {
    test('parses plain numbers with dot or comma', () {
      expect(AmountExpressionParser.evaluate('42.50'), 42.5);
      expect(AmountExpressionParser.evaluate('42,50'), 42.5);
      expect(AmountExpressionParser.evaluate('100'), 100.0);
    });

    test('evaluates arithmetic expressions with operator precedence', () {
      expect(AmountExpressionParser.evaluate('100+25.5'), 125.5);
      expect(AmountExpressionParser.evaluate('200-45'), 155.0);
      expect(AmountExpressionParser.evaluate('10+5*2'), 20.0);
      expect(AmountExpressionParser.evaluate('300/2+50'), 200.0);
      expect(AmountExpressionParser.evaluate('100×1.5÷3'), 50.0);
    });

    test('handles trailing operator and division by zero safely', () {
      expect(AmountExpressionParser.evaluate('100+'), 100.0);
      expect(AmountExpressionParser.evaluate('10/0'), isNull);
      expect(AmountExpressionParser.evaluate(''), isNull);
    });

    test('does not commit an incomplete calculation', () {
      expect(AmountExpressionParser.evaluateComplete('100+'), isNull);
      expect(AmountExpressionParser.evaluateComplete('5÷ '), isNull);
      expect(AmountExpressionParser.evaluateComplete('100+2,5'), 102.5);
    });

    test('formats results cleanly without trailing zeros', () {
      expect(AmountExpressionParser.formatResult(150.0), '150');
      expect(AmountExpressionParser.formatResult(42.5), '42.5');
      expect(AmountExpressionParser.formatResult(42.55), '42.55');
    });
  });
}
