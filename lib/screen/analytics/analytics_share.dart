import 'package:intl/intl.dart';

class AnalyticsShare {
  AnalyticsShare(String locale)
    : _format = NumberFormat.decimalPercentPattern(
        locale: locale,
        decimalDigits: 1,
      )..minimumFractionDigits = 0;

  final NumberFormat _format;

  String _compact(num ratio) =>
      _format.format(ratio).replaceAll(RegExp(r'[\s\u00A0\u202F]+%'), '%');

  String format(double amount, double total, {int? tenths}) {
    if (total <= 0) return '—';
    final rounded = tenths ?? (amount / total * 1000).round();
    if (rounded == 0 && amount > 0) return '<${_compact(0.001)}';
    if (rounded == 1000 && total - amount > 1e-9) {
      return '>${_compact(0.999)}';
    }
    return _compact(rounded / 1000);
  }
}
