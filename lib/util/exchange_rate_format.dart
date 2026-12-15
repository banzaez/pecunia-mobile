/// Formats an exchange rate for UI display and transfer descriptions.
String formatExchangeRate(double rate) {
  if (!rate.isFinite || rate <= 0) return '1';
  if (rate >= 100) return rate.toStringAsFixed(2);
  if (rate >= 0.01) {
    final fixed = rate.toStringAsFixed(4);
    final dotIndex = fixed.indexOf('.');
    if (dotIndex < 0) return fixed;
    var end = fixed.length;
    final minEnd = dotIndex + 3; // Keep at least 2 decimal places.
    while (end > minEnd && fixed[end - 1] == '0') {
      end--;
    }
    return fixed.substring(0, end);
  }
  final fixed8 = _stripTrailingZeros(rate.toStringAsFixed(8));
  if (fixed8 != '0' && fixed8.isNotEmpty) return fixed8;
  final fixed10 = _stripTrailingZeros(rate.toStringAsFixed(10));
  if (fixed10 != '0' && fixed10.isNotEmpty) return fixed10;
  return rate.toStringAsPrecision(4);
}

/// Formats an exchange rate for editable text fields without scientific notation.
String formatExchangeRateInput(double rate) {
  if (!rate.isFinite || rate <= 0) return '';
  final decimals = rate >= 0.01 ? 5 : 8;
  final primary = _stripTrailingZeros(rate.toStringAsFixed(decimals));
  if (primary != '0' && primary.isNotEmpty) return primary;
  final fallback = _stripTrailingZeros(rate.toStringAsFixed(10));
  if (fallback != '0' && fallback.isNotEmpty) return fallback;
  return '';
}

String _stripTrailingZeros(String fixed) {
  if (!fixed.contains('.')) return fixed;
  return fixed
      .replaceFirst(RegExp(r'0+$'), '')
      .replaceFirst(RegExp(r'\.$'), '');
}
