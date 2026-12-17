import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/widgets/app_bottom_sheet.dart';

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

class _AppDatePickerSheet extends StatefulWidget {
  const _AppDatePickerSheet({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
  });

  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;

  @override
  State<_AppDatePickerSheet> createState() => _AppDatePickerSheetState();
}

class _AppDatePickerSheetState extends State<_AppDatePickerSheet> {
  late DateTime _selected;
  late DateTime _displayedMonth;

  @override
  void initState() {
    super.initState();
    _selected = _clampDate(
      widget.initialDate,
      widget.firstDate,
      widget.lastDate,
    );
    _displayedMonth = DateTime(_selected.year, _selected.month);
  }

  void _selectAndPop(DateTime date) {
    AppHaptics.selection();
    Navigator.of(context)
        .pop(_clampDate(date, widget.firstDate, widget.lastDate));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final now = DateTime.now().startOfDay;
    final yesterday = DateUtils.addDaysToDate(now, -1);
    final tomorrow = DateUtils.addDaysToDate(now, 1);
    bool allowed(DateTime date) =>
        !date.isBefore(widget.firstDate) && !date.isAfter(widget.lastDate);
    final formattedSelected = DateFormat.yMMMEd(locale).format(_selected);

    return _PickerShell(
      title: l10n.datePickerSelectDate,
      subtitle: formattedSelected,
      presets: [
        if (allowed(now))
          _PresetChip(
            label: l10n.dateToday,
            isSelected: _selected == now,
            onTap: () => _selectAndPop(now),
          ),
        if (allowed(yesterday))
          _PresetChip(
            label: l10n.dateYesterday,
            isSelected: _selected == yesterday,
            onTap: () => _selectAndPop(yesterday),
          ),
        if (allowed(tomorrow))
          _PresetChip(
            label: l10n.dateTomorrow,
            isSelected: _selected == tomorrow,
            onTap: () => _selectAndPop(tomorrow),
          ),
      ],
      calendar: _MonthCalendarGrid(
        displayedMonth: _displayedMonth,
        firstDate: widget.firstDate,
        lastDate: widget.lastDate,
        rangeStart: _selected,
        rangeEnd: _selected,
        onMonthChanged: (m) => setState(() => _displayedMonth = m),
        onDayTap: (day) {
          AppHaptics.selection();
          setState(() => _selected = day);
        },
      ),
      applyLabel: l10n.datePickerApply,
      onApply: () {
        AppHaptics.light();
        Navigator.of(context).pop(_selected);
      },
    );
  }
}

class _AppDateRangePickerSheet extends StatefulWidget {
  const _AppDateRangePickerSheet({
    required this.firstDate,
    required this.lastDate,
    this.initialDateRange,
  });

  final DateTime firstDate;
  final DateTime lastDate;
  final DateTimeRange? initialDateRange;

  @override
  State<_AppDateRangePickerSheet> createState() =>
      _AppDateRangePickerSheetState();
}

class _AppDateRangePickerSheetState extends State<_AppDateRangePickerSheet> {
  late DateTime _start;
  late DateTime? _end;
  late DateTime _displayedMonth;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialDateRange;
    _start = _clampDate(
      initial?.start ?? DateTime.now(),
      widget.firstDate,
      widget.lastDate,
    );
    _end = _clampDate(
      initial?.end ?? _start,
      widget.firstDate,
      widget.lastDate,
    );
    _displayedMonth = _end!.startOfMonth;
  }

  void _applyPreset(DateTime start, DateTime end) {
    AppHaptics.selection();
    setState(() {
      _start = start;
      _end = end;
      _displayedMonth = end.startOfMonth;
    });
  }

  void _onDayTap(DateTime day) {
    AppHaptics.selection();
    setState(() {
      if (_end != null) {
        _start = day;
        _end = null;
      } else if (day.isBefore(_start)) {
        _end = _start;
        _start = day;
      } else {
        _end = day;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final now = DateTime.now().startOfDay;

    final last7Start = DateUtils.addDaysToDate(now, -6);
    final last30Start = DateUtils.addDaysToDate(now, -29);
    final thisMonthStart = DateTime(now.year, now.month, 1);
    final thisMonthEnd = DateTime(now.year, now.month + 1, 0);
    final prevMonth = DateTime(now.year, now.month - 1, 1);
    final lastMonthEnd = DateTime(prevMonth.year, prevMonth.month + 1, 0);
    final thisYearStart = DateTime(now.year, 1, 1);

    return _PickerShell(
      title: _end == null
          ? MaterialLocalizations.of(context).dateRangeEndLabel
          : l10n.datePickerSelectRange,
      subtitle: formatDateRange(_start, _end ?? _start, locale),
      presets: [
        for (final (label, start, end) in [
          (l10n.dateRangeLast7Days, last7Start, now),
          (l10n.dateRangeLast30Days, last30Start, now),
          (l10n.periodThisMonth, thisMonthStart, thisMonthEnd),
          (l10n.periodLastMonth, prevMonth, lastMonthEnd),
          (l10n.dateRangeThisYear, thisYearStart, now),
        ])
          if (!start.isBefore(widget.firstDate) &&
              !end.isAfter(widget.lastDate))
            _PresetChip(
              label: label,
              isSelected: _start == start && _end == end,
              onTap: () => _applyPreset(start, end),
            ),
      ],
      calendar: _MonthCalendarGrid(
        displayedMonth: _displayedMonth,
        firstDate: widget.firstDate,
        lastDate: widget.lastDate,
        rangeStart: _start,
        rangeEnd: _end,
        onMonthChanged: (m) => setState(() => _displayedMonth = m),
        onDayTap: _onDayTap,
      ),
      applyLabel: l10n.datePickerApply,
      onApply: () {
        AppHaptics.light();
        Navigator.of(context)
            .pop(DateTimeRange(start: _start, end: _end ?? _start));
      },
    );
  }
}

class _PickerShell extends StatelessWidget {
  const _PickerShell({
    required this.title,
    required this.subtitle,
    required this.presets,
    required this.calendar,
    required this.applyLabel,
    required this.onApply,
  });

  final String title;
  final String subtitle;
  final List<Widget> presets;
  final Widget calendar;
  final String applyLabel;
  final VoidCallback? onApply;

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final primary = AppColors.primary(context);
    final onPrimary = AppColors.onPrimary(context);
    final onSurface = AppColors.onSurface(context);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(0, 10, 0, bottomPadding + 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: BottomSheetHandle()),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyle.titleLg(color: onSurface),
                      ),
                      if (subtitle.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer(context),
                            borderRadius: AppRadius.fullAll,
                          ),
                          child: Text(
                            subtitle,
                            style:
                                AppTextStyle.labelMd(
                                  color: AppColors.onPrimaryContainer(context),
                                ).copyWith(
                                  fontFeatures: AppTextStyle.tabularFigures,
                                ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Material(
                  color: AppColors.surfaceContainerLow(context),
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: onSurface,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (presets.isNotEmpty) ...[
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  for (var i = 0; i < presets.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    presets[i],
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLowest(context),
                borderRadius: AppRadius.xlAll,
                border: Border.all(color: AppColors.outlineVariant(context)),
              ),
              child: calendar,
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              height: 48,
              child: FilledButton(
                onPressed: onApply,
                style: FilledButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: onPrimary,
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  applyLabel,
                  style: AppTextStyle.titleMd(color: onPrimary),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PresetChip extends StatelessWidget {
  const _PresetChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = isSelected
        ? AppColors.inverseSurface(context)
        : AppColors.surfaceContainerLow(context);
    final fg = isSelected
        ? AppColors.inverseOnSurface(context)
        : AppColors.onSurfaceVariant(context);

    return Material(
      color: bg,
      shape: StadiumBorder(
        side: isSelected
            ? BorderSide.none
            : BorderSide(color: AppColors.outlineVariant(context)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Text(label, style: AppTextStyle.labelMd(color: fg)),
        ),
      ),
    );
  }
}

class _MonthCalendarGrid extends StatelessWidget {
  const _MonthCalendarGrid({
    required this.displayedMonth,
    required this.firstDate,
    required this.lastDate,
    required this.rangeStart,
    required this.rangeEnd,
    required this.onMonthChanged,
    required this.onDayTap,
  });

  final DateTime displayedMonth;
  final DateTime firstDate;
  final DateTime lastDate;
  final DateTime? rangeStart;
  final DateTime? rangeEnd;
  final ValueChanged<DateTime> onMonthChanged;
  final ValueChanged<DateTime> onDayTap;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final primary = AppColors.primary(context);
    final onPrimary = AppColors.onPrimary(context);
    final onSurface = AppColors.onSurface(context);
    final muted = AppColors.onSurfaceVariant(context);

    final rawMonthLabel = DateFormat(
      'LLLL yyyy',
      locale,
    ).format(displayedMonth);
    final monthLabel = rawMonthLabel.isEmpty
        ? ''
        : rawMonthLabel[0].toUpperCase() + rawMonthLabel.substring(1);

    final prevMonth = DateTime(displayedMonth.year, displayedMonth.month - 1);
    final nextMonth = DateTime(displayedMonth.year, displayedMonth.month + 1);
    final minMonth = DateTime(firstDate.year, firstDate.month);
    final maxMonth = DateTime(lastDate.year, lastDate.month);
    final canGoPrev = !prevMonth.isBefore(minMonth);
    final canGoNext = !nextMonth.isAfter(maxMonth);

    final material = MaterialLocalizations.of(context);
    final firstWeekday = material.firstDayOfWeekIndex;
    final weekdayFmt = DateFormat.E(locale);
    // 7 January 2024 was Sunday (index zero in MaterialLocalizations).
    final weekdays = List.generate(
      7,
      (i) => weekdayFmt.format(DateTime(2024, 1, 7 + firstWeekday + i)),
    );

    final leadingEmpty = (displayedMonth.weekday - firstWeekday) % 7;
    final daysInMonth = DateTime(
      displayedMonth.year,
      displayedMonth.month + 1,
      0,
    ).day;
    final totalCells = ((leadingEmpty + daysInMonth + 6) ~/ 7) * 7;

    final today = DateTime.now().startOfDay;
    final cleanFirst = firstDate;
    final cleanLast = lastDate;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            _NavIconButton(
              icon: Icons.chevron_left_rounded,
              enabled: canGoPrev,
              onTap: () {
                AppHaptics.selection();
                onMonthChanged(prevMonth);
              },
            ),
            Expanded(
              child: TextButton.icon(
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.expand_more_rounded, size: 18),
                label: Text(
                  monthLabel,
                  textAlign: TextAlign.center,
                  style: AppTextStyle.titleMd(color: onSurface),
                ),
                onPressed: () async {
                  final year = await showDialog<DateTime>(
                    context: context,
                    builder: (dialogContext) => Dialog(
                      child: SizedBox(
                        width: 320,
                        height: 300,
                        child: YearPicker(
                          firstDate: firstDate,
                          lastDate: lastDate,
                          selectedDate: displayedMonth,
                          onChanged: (date) =>
                              Navigator.pop(dialogContext, date),
                        ),
                      ),
                    ),
                  );
                  if (year == null || !context.mounted) return;
                  onMonthChanged(
                    _clampDate(
                      DateTime(year.year, displayedMonth.month),
                      minMonth,
                      maxMonth,
                    ),
                  );
                },
              ),
            ),
            _NavIconButton(
              icon: Icons.chevron_right_rounded,
              enabled: canGoNext,
              onTap: () {
                AppHaptics.selection();
                onMonthChanged(nextMonth);
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final w in weekdays)
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      w.toUpperCase(),
                      style: AppTextStyle.labelSm(color: muted),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        for (var row = 0; row < totalCells ~/ 7; row++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                for (var col = 0; col < 7; col++)
                  Expanded(
                    child: _buildDayCell(
                      context,
                      dayNumber: row * 7 + col - leadingEmpty + 1,
                      daysInMonth: daysInMonth,
                      displayedMonth: displayedMonth,
                      cleanFirst: cleanFirst,
                      cleanLast: cleanLast,
                      today: today,
                      primary: primary,
                      onPrimary: onPrimary,
                      onSurface: onSurface,
                      muted: muted,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildDayCell(
    BuildContext context, {
    required int dayNumber,
    required int daysInMonth,
    required DateTime displayedMonth,
    required DateTime cleanFirst,
    required DateTime cleanLast,
    required DateTime today,
    required Color primary,
    required Color onPrimary,
    required Color onSurface,
    required Color muted,
  }) {
    if (dayNumber < 1 || dayNumber > daysInMonth) {
      return const SizedBox(height: 38);
    }

    final date = DateTime(displayedMonth.year, displayedMonth.month, dayNumber);
    final isDisabled = date.isBefore(cleanFirst) || date.isAfter(cleanLast);
    final isStart = rangeStart != null && date == rangeStart;
    final isEnd = rangeEnd != null && date == rangeEnd;
    final isEndpoint = isStart || isEnd;
    final isInRange =
        rangeStart != null &&
        rangeEnd != null &&
        date.isAfter(rangeStart!) &&
        date.isBefore(rangeEnd!);
    final isToday = date == today;

    final rangeFill = primary.withValues(alpha: 0.14);
    final hasRangeSpan =
        rangeStart != null && rangeEnd != null && rangeStart != rangeEnd;

    return SizedBox(
      height: 38,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (isInRange)
            Positioned.fill(child: ColoredBox(color: rangeFill))
          else if (hasRangeSpan && isStart)
            PositionedDirectional(
              start: 18,
              end: 0,
              top: 0,
              bottom: 0,
              child: ColoredBox(color: rangeFill),
            )
          else if (hasRangeSpan && isEnd)
            PositionedDirectional(
              end: 18,
              start: 0,
              top: 0,
              bottom: 0,
              child: ColoredBox(color: rangeFill),
            ),
          Material(
            color: isEndpoint ? primary : Colors.transparent,
            shape: CircleBorder(
              side: !isEndpoint && isToday
                  ? BorderSide(color: primary, width: 1.5)
                  : BorderSide.none,
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: isDisabled ? null : () => onDayTap(date),
              child: SizedBox(
                width: 36,
                height: 36,
                child: Center(
                  child: Text(
                    MaterialLocalizations.of(context).formatDecimal(dayNumber),
                    semanticsLabel: MaterialLocalizations.of(context)
                        .formatFullDate(date),
                    style:
                        AppTextStyle.bodyMd(
                          color: isDisabled
                              ? muted.withValues(alpha: 0.35)
                              : isEndpoint
                              ? onPrimary
                              : isToday
                              ? primary
                              : onSurface,
                        ).copyWith(
                          fontWeight: isEndpoint || isToday
                              ? FontWeight.w600
                              : null,
                          fontFeatures: AppTextStyle.tabularFigures,
                        ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavIconButton extends StatelessWidget {
  const _NavIconButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = enabled
        ? AppColors.onSurface(context)
        : AppColors.onSurfaceVariant(context).withValues(alpha: 0.35);

    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: SizedBox(
          width: 34,
          height: 34,
          child: Icon(icon, size: 22, color: color),
        ),
      ),
    );
  }
}

class _AppMonthPickerSheet extends StatefulWidget {
  const _AppMonthPickerSheet({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
  });

  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;

  @override
  State<_AppMonthPickerSheet> createState() => _AppMonthPickerSheetState();
}

class _AppMonthPickerSheetState extends State<_AppMonthPickerSheet> {
  late int _selectedYear;
  late int _selectedMonth;
  late int _displayedYear;

  @override
  void initState() {
    super.initState();
    final clamped = _clampDate(
      widget.initialDate,
      widget.firstDate,
      widget.lastDate,
    );
    _selectedYear = clamped.year;
    _selectedMonth = clamped.month;
    _displayedYear = clamped.year;
  }

  bool _isMonthAllowed(int year, int month) {
    final start = DateTime(year, month);
    final end = DateTime(year, month + 1, 0);
    return !end.isBefore(widget.firstDate) && !start.isAfter(widget.lastDate);
  }

  void _selectAndPop(DateTime date) {
    AppHaptics.selection();
    Navigator.of(context).pop(DateTime(date.year, date.month));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month);
    final lastMonth = DateTime(now.year, now.month - 1);
    final primary = AppColors.primary(context);
    final onPrimary = AppColors.onPrimary(context);
    final onSurface = AppColors.onSurface(context);
    final disabledColor = AppColors.onSurfaceVariant(context)
        .withValues(alpha: 0.35);

    final selectedDate = DateTime(_selectedYear, _selectedMonth);
    final rawSubtitle = DateFormat.yMMMM(locale).format(selectedDate);
    final subtitle = rawSubtitle.isEmpty
        ? ''
        : '${rawSubtitle[0].toUpperCase()}${rawSubtitle.substring(1)}';

    final canPrevYear = _displayedYear > widget.firstDate.year;
    final canNextYear = _displayedYear < widget.lastDate.year;

    return _PickerShell(
      title: l10n.analyticsPeriodMonth,
      subtitle: subtitle,
      presets: [
        if (_isMonthAllowed(thisMonth.year, thisMonth.month))
          _PresetChip(
            label: l10n.periodThisMonth,
            isSelected:
                _selectedYear == thisMonth.year &&
                _selectedMonth == thisMonth.month,
            onTap: () => _selectAndPop(thisMonth),
          ),
        if (_isMonthAllowed(lastMonth.year, lastMonth.month))
          _PresetChip(
            label: l10n.periodLastMonth,
            isSelected:
                _selectedYear == lastMonth.year &&
                _selectedMonth == lastMonth.month,
            onTap: () => _selectAndPop(lastMonth),
          ),
      ],
      calendar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              _NavIconButton(
                icon: Icons.chevron_left_rounded,
                enabled: canPrevYear,
                onTap: () {
                  AppHaptics.selection();
                  setState(() => _displayedYear--);
                },
              ),
              Expanded(
                child: Text(
                  '$_displayedYear',
                  textAlign: TextAlign.center,
                  style: AppTextStyle.titleMd(color: onSurface)
                      .copyWith(fontFeatures: AppTextStyle.tabularFigures),
                ),
              ),
              _NavIconButton(
                icon: Icons.chevron_right_rounded,
                enabled: canNextYear,
                onTap: () {
                  AppHaptics.selection();
                  setState(() => _displayedYear++);
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var row = 0; row < 4; row++)
            Padding(
              padding: EdgeInsets.only(bottom: row < 3 ? 6 : 0),
              child: Row(
                children: [
                  for (var col = 0; col < 3; col++) ...[
                    if (col > 0) const SizedBox(width: 6),
                    Expanded(
                      child: Builder(
                        builder: (context) {
                          final month = row * 3 + col + 1;
                          final allowed = _isMonthAllowed(
                            _displayedYear,
                            month,
                          );
                          final isSelected =
                              _displayedYear == _selectedYear &&
                              month == _selectedMonth;
                          final isCurrent =
                              _displayedYear == now.year && month == now.month;
                          final rawLabel = DateFormat.MMM(locale)
                              .format(DateTime(_displayedYear, month));
                          final label = rawLabel.isEmpty
                              ? ''
                              : '${rawLabel[0].toUpperCase()}${rawLabel.substring(1)}';

                          return Material(
                            color: isSelected ? primary : Colors.transparent,
                            shape: StadiumBorder(
                              side: isCurrent && !isSelected
                                  ? BorderSide(color: primary)
                                  : BorderSide.none,
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: allowed
                                  ? () {
                                      AppHaptics.selection();
                                      setState(() {
                                        _selectedYear = _displayedYear;
                                        _selectedMonth = month;
                                      });
                                    }
                                  : null,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                child: Text(
                                  label,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyle.labelLg(
                                    color: !allowed
                                        ? disabledColor
                                        : isSelected
                                        ? onPrimary
                                        : isCurrent
                                        ? primary
                                        : onSurface,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
      applyLabel: l10n.datePickerApply,
      onApply: () => Navigator.of(context).pop(selectedDate),
    );
  }
}

class _AppYearPickerSheet extends StatefulWidget {
  const _AppYearPickerSheet({
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
  });

  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;

  @override
  State<_AppYearPickerSheet> createState() => _AppYearPickerSheetState();
}

class _AppYearPickerSheetState extends State<_AppYearPickerSheet> {
  static const _pageSize = 12;

  late int _selectedYear;
  late int _pageStartYear;

  @override
  void initState() {
    super.initState();
    final clamped = _clampDate(
      widget.initialDate,
      widget.firstDate,
      widget.lastDate,
    );
    _selectedYear = clamped.year;
    _pageStartYear = clamped.year - (clamped.year % _pageSize);
  }

  void _selectAndPop(int year) {
    AppHaptics.selection();
    Navigator.of(context).pop(DateTime(year, widget.initialDate.month));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final nowYear = DateTime.now().year;
    final primary = AppColors.primary(context);
    final onPrimary = AppColors.onPrimary(context);
    final onSurface = AppColors.onSurface(context);
    final disabledColor = AppColors.onSurfaceVariant(context)
        .withValues(alpha: 0.35);

    final firstYear = widget.firstDate.year;
    final lastYear = widget.lastDate.year;
    final pageEndYear = _pageStartYear + _pageSize - 1;
    final canPrevPage = _pageStartYear > firstYear;
    final canNextPage = pageEndYear < lastYear;

    return _PickerShell(
      title: l10n.analyticsPeriodYear,
      subtitle: '$_selectedYear',
      presets: [
        if (nowYear >= firstYear && nowYear <= lastYear)
          _PresetChip(
            label: l10n.dateRangeThisYear,
            isSelected: _selectedYear == nowYear,
            onTap: () => _selectAndPop(nowYear),
          ),
        if (nowYear - 1 >= firstYear && nowYear - 1 <= lastYear)
          _PresetChip(
            label: l10n.periodLastYear,
            isSelected: _selectedYear == nowYear - 1,
            onTap: () => _selectAndPop(nowYear - 1),
          ),
      ],
      calendar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              _NavIconButton(
                icon: Icons.chevron_left_rounded,
                enabled: canPrevPage,
                onTap: () {
                  AppHaptics.selection();
                  setState(() => _pageStartYear -= _pageSize);
                },
              ),
              Expanded(
                child: Text(
                  '$_pageStartYear – $pageEndYear',
                  textAlign: TextAlign.center,
                  style: AppTextStyle.titleMd(color: onSurface)
                      .copyWith(fontFeatures: AppTextStyle.tabularFigures),
                ),
              ),
              _NavIconButton(
                icon: Icons.chevron_right_rounded,
                enabled: canNextPage,
                onTap: () {
                  AppHaptics.selection();
                  setState(() => _pageStartYear += _pageSize);
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (var row = 0; row < 4; row++)
            Padding(
              padding: EdgeInsets.only(bottom: row < 3 ? 6 : 0),
              child: Row(
                children: [
                  for (var col = 0; col < 3; col++) ...[
                    if (col > 0) const SizedBox(width: 6),
                    Expanded(
                      child: Builder(
                        builder: (context) {
                          final year = _pageStartYear + row * 3 + col;
                          final allowed = year >= firstYear && year <= lastYear;
                          final isSelected = year == _selectedYear;
                          final isCurrent = year == nowYear;

                          return Material(
                            color: isSelected ? primary : Colors.transparent,
                            shape: StadiumBorder(
                              side: isCurrent && !isSelected
                                  ? BorderSide(color: primary)
                                  : BorderSide.none,
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: allowed
                                  ? () {
                                      AppHaptics.selection();
                                      setState(() => _selectedYear = year);
                                    }
                                  : null,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                child: Text(
                                  '$year',
                                  textAlign: TextAlign.center,
                                  style:
                                      AppTextStyle.labelLg(
                                        color: !allowed
                                            ? disabledColor
                                            : isSelected
                                            ? onPrimary
                                            : isCurrent
                                            ? primary
                                            : onSurface,
                                      ).copyWith(
                                        fontFeatures:
                                            AppTextStyle.tabularFigures,
                                      ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
      applyLabel: l10n.datePickerApply,
      onApply: () => _selectAndPop(_selectedYear),
    );
  }
}
