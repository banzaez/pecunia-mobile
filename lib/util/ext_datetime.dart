import 'package:intl/intl.dart';
import 'package:pecunia/l10n/app_localizations.dart';

extension DateTimeExtension on DateTime {
  static final Map<String, DateFormat> _formatCache = {};

  String get _locale => Intl.getCurrentLocale();

  DateFormat _formatter(String pattern, [String? locale]) {
    final effectiveLocale = locale ?? _locale;
    return _formatCache.putIfAbsent(
      '$pattern|$effectiveLocale',
      () => DateFormat(pattern, effectiveLocale),
    );
  }

  String get formatDDMMYYYY => _formatter("dd.MM.yyyy").format(this);

  String get formatDDMMSYYYY => _formatter("dd.MM yyyy").format(this);

  String get formatDDMMM => _formatter("dd MMM").format(this);

  String get formatMMMM => _formatter("MMMM").format(this);

  String get formatHourMin => _formatter("HH:mm").format(this);

  String get formatYYYYMMDD => _formatter("yyyy.MM.dd").format(this);

  String toFormat(String format, {String? locale}) =>
      _formatter(format, locale).format(this);

  // --------------------------------------------------------------------------------------------

  DateTime get startOfDay => DateTime(year, month, day);

  DateTime get endOfDay => DateTime(year, month, day, 23, 59, 59, 999);

  DateTime get startOfMonth => DateTime(year, month, 1);

  DateTime get endOfMonth {
    DateTime startOfNextMonth = (month < 12)
        ? DateTime(year, month + 1, 1)
        : DateTime(year + 1, 1, 1);
    return startOfNextMonth.subtract(const Duration(milliseconds: 1));
  }

  DateTime get startOfYear => DateTime(year, 1, 1);

  DateTime get endOfYear => DateTime(year, 12, 31, 23, 59, 59, 999);

  // --------------------------------------------------------------------------------------------

  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  bool get isYesterday {
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    return year == yesterday.year &&
        month == yesterday.month &&
        day == yesterday.day;
  }

  int get daysInMonth => DateTime(year, month + 1, 0).day;

  DateTime withCalendarDate(DateTime day) =>
      copyWith(year: day.year, month: day.month, day: day.day);

  String toRelativeDateLabel(AppLocalizations l10n, String locale) {
    final now = DateTime.now();
    final relative = switch (startOfDay) {
      final day when day == now.startOfDay => l10n.dateToday,
      final day when day == DateTime(now.year, now.month, now.day - 1) =>
        l10n.dateYesterday,
      final day when day == DateTime(now.year, now.month, now.day + 1) =>
        l10n.dateTomorrow,
      _ => null,
    };
    if (relative == null) return DateFormat.yMMMd(locale).format(this);
    return '$relative, ${DateFormat.MMMd(locale).format(this)}';
  }
}

/// Inclusive calendar dates, including the year on both sides of New Year.
String formatDateRange(DateTime start, DateTime end, String locale) {
  final full = DateFormat.yMMMd(locale);
  if (start.startOfDay == end.startOfDay) return full.format(start);
  final first = start.year == end.year ? DateFormat.MMMd(locale) : full;
  return '${first.format(start)} – ${full.format(end)}';
}
