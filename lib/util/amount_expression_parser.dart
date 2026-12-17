/// Evaluates simple positive arithmetic expressions (`+`, `-`, `*`, `/`)
/// for amount fields (e.g. `120+45.5` -> `165.5`).
abstract final class AmountExpressionParser {
  /// Editing previews may show the prefix of "12+", but saving requires
  /// a value on both sides of every operator.
  static double? evaluateComplete(String raw) {
    final text = raw.trim();
    if (text.isEmpty || hasOperator(text[text.length - 1])) return null;
    return evaluate(text);
  }

  static double? evaluate(String raw) {
    final normalized = raw
        .replaceAll(',', '.')
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('−', '-')
        .replaceAll(' ', '');
    if (normalized.isEmpty) return null;

    final plain = double.tryParse(normalized);
    if (plain != null) {
      return plain.isFinite ? plain : null;
    }

    // Tokenize numbers and operators (+, -, *, /)
    final tokens = <String>[];
    final buffer = StringBuffer();
    for (var i = 0; i < normalized.length; i++) {
      final ch = normalized[i];
      if (ch == '+' || ch == '-' || ch == '*' || ch == '/') {
        if (buffer.isEmpty) {
          // Allow leading unary minus only on first token
          if (ch == '-' && tokens.isEmpty) {
            buffer.write(ch);
            continue;
          }
          return null;
        }
        tokens.add(buffer.toString());
        buffer.clear();
        tokens.add(ch);
      } else {
        buffer.write(ch);
      }
    }
    if (buffer.isNotEmpty) {
      tokens.add(buffer.toString());
    }

    // Trailing operator (e.g. "100+") -> evaluate the prefix if valid
    if (tokens.isNotEmpty &&
        (tokens.last == '+' ||
            tokens.last == '-' ||
            tokens.last == '*' ||
            tokens.last == '/')) {
      tokens.removeLast();
    }
    if (tokens.isEmpty) return null;

    // First pass: * and /
    final reduced = <Object>[];
    final firstNum = double.tryParse(tokens.first);
    if (firstNum == null || !firstNum.isFinite) return null;
    reduced.add(firstNum);

    for (var i = 1; i + 1 < tokens.length; i += 2) {
      final op = tokens[i];
      final rhs = double.tryParse(tokens[i + 1]);
      if (rhs == null || !rhs.isFinite) return null;
      if (op == '*') {
        reduced[reduced.length - 1] = (reduced.last as double) * rhs;
      } else if (op == '/') {
        if (rhs == 0) return null;
        reduced[reduced.length - 1] = (reduced.last as double) / rhs;
      } else {
        reduced.add(op);
        reduced.add(rhs);
      }
    }

    // Second pass: + and -
    var result = reduced.first as double;
    for (var i = 1; i + 1 < reduced.length; i += 2) {
      final op = reduced[i] as String;
      final rhs = reduced[i + 1] as double;
      if (op == '+') {
        result += rhs;
      } else if (op == '-') {
        result -= rhs;
      }
    }

    if (!result.isFinite) return null;
    final scaled = result * 100;
    if (!scaled.isFinite) return null;
    return scaled.roundToDouble() / 100;
  }

  static bool hasOperator(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return false;
    return trimmed.contains('+') ||
        trimmed.contains('-') ||
        trimmed.contains('*') ||
        trimmed.contains('/') ||
        trimmed.contains('×') ||
        trimmed.contains('÷') ||
        trimmed.contains('−');
  }

  static String formatResult(double value) {
    if (!value.isFinite) return '';
    if (value == value.roundToDouble()) {
      if (value.abs() <= 9007199254740991) {
        return value.toInt().toString();
      }
      return value.toStringAsFixed(0);
    }
    return value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  }
}
