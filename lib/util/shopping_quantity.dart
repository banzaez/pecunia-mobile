/// Quantities can have more precision than a monetary amount (e.g. 0.125 kg).
abstract final class ShoppingQuantity {
  static double? parse(String raw) {
    final value = double.tryParse(raw.trim().replaceAll(',', '.'));
    return value != null && value.isFinite && value > 0 ? value : null;
  }

  static String format(double value) =>
      value.toString().replaceFirst(RegExp(r'\.0$'), '');

  static String step(String raw, int delta) {
    final current = parse(raw) ?? 1;
    final next = current + delta;
    // Keep the original fraction when adding/subtracting whole units.
    final digits = raw.trim().split(RegExp('[.,]'));
    if (digits.length == 2 && digits.last.length <= 20) {
      return format(double.parse(next.toStringAsFixed(digits.last.length)));
    }
    return format(next);
  }
}
