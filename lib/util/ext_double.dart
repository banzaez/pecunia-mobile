import 'package:intl/intl.dart';

extension DoubleExtension on double {
  static final NumberFormat _roundedFormat = NumberFormat("#,##0", "en_US");
  static final NumberFormat _decimalFormat = NumberFormat("#,##0.00", "en_US");

  String get formatSum => formatSumCustom(roundUp: false);

  String formatSumCustom({bool roundUp = false}) =>
      (roundUp ? _roundedFormat : _decimalFormat)
          .format(this)
          .replaceAll(',', ' ');

  String formatCurrency(
    String? symbol, {
    bool roundUp = false,
    bool symbolPrefix = true,
    String? sign,
  }) {
    final raw = formatSumCustom(roundUp: roundUp);
    final zero = roundUp ? '0' : '0.00';
    final formatted = raw == '-$zero' ? zero : raw;
    final sym = symbol;
    final hasSym = sym != null && sym.isNotEmpty;
    final isPrefix = symbolPrefix && (sym == '\$' || sym == '€' || sym == '£');

    if (sign != null && formatted != zero) {
      if (!hasSym) return '$sign$formatted';
      return isPrefix ? '$sign$sym$formatted' : '$sign$formatted $sym';
    }

    if (!hasSym) return formatted;
    if (isPrefix) {
      if (formatted.startsWith('-')) {
        return '-$sym${formatted.substring(1)}';
      }
      return '$sym$formatted';
    }
    return '$formatted $sym';
  }
}
