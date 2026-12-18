import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/widgets/app_bottom_sheet.dart';


part 'app_date_picker/date_picker_sheets.dart';
part 'app_date_picker/date_picker_calendar.dart';
part 'app_date_picker/period_picker_sheets.dart';
/// Calendar bounds are inclusive. Date-only values use local midnight.
/// Use [preserveTime] for timestamps such as transactions and payments.
Future<DateTime?> showAppDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
  bool preserveTime = false,
}) async {
  final day = await _showCalendar<DateTime>(
    context,
    (first, last) => _AppDatePickerSheet(
      initialDate: initialDate,
      firstDate: first,
      lastDate: last,
    ),
    firstDate: firstDate,
    lastDate: lastDate,
  );
  if (day == null || !preserveTime) return day;
  return initialDate.withCalendarDate(day);
}

Future<DateTimeRange?> showAppDateRangePicker({
  required BuildContext context,
  DateTime? firstDate,
  DateTime? lastDate,
  DateTimeRange? initialDateRange,
}) => _showCalendar<DateTimeRange>(
  context,
  (first, last) => _AppDateRangePickerSheet(
    firstDate: first,
    lastDate: last,
    initialDateRange: initialDateRange,
  ),
  firstDate: firstDate,
  lastDate: lastDate,
);

Future<DateTime?> showAppMonthPicker({
  required BuildContext context,
  required DateTime initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
}) => _showCalendar<DateTime>(
  context,
  (first, last) => _AppMonthPickerSheet(
    initialDate: initialDate,
    firstDate: first,
    lastDate: last,
  ),
  firstDate: firstDate,
  lastDate: lastDate,
);

Future<DateTime?> showAppYearPicker({
  required BuildContext context,
  required DateTime initialDate,
  DateTime? firstDate,
  DateTime? lastDate,
}) => _showCalendar<DateTime>(
  context,
  (first, last) => _AppYearPickerSheet(
    initialDate: initialDate,
    firstDate: first,
    lastDate: last,
  ),
  firstDate: firstDate,
  lastDate: lastDate,
);

Future<T?> _showCalendar<T>(
  BuildContext context,
  Widget Function(DateTime, DateTime) build, {
  DateTime? firstDate,
  DateTime? lastDate,
}) {
  final first = firstDate?.startOfDay ?? DateTime(2000);
  final last =
      lastDate?.startOfDay ?? DateTime(DateTime.now().year + 5, 12, 31);
  if (last.isBefore(first)) throw ArgumentError('lastDate precedes firstDate');
  FocusScope.of(context).unfocus();
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: AppColors.sheetBackground(context),
    barrierColor: isDark ? Colors.black.withValues(alpha: 0.7) : Colors.black54,
    shape: RoundedRectangleBorder(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      side: BorderSide(color: AppColors.cardBorder(context)),
    ),
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => build(first, last),
  );
}

DateTime _clampDate(DateTime d, DateTime min, DateTime max) {
  final clean = d.startOfDay;
  if (clean.isBefore(min)) return min;
  if (clean.isAfter(max)) return max;
  return clean;
}

