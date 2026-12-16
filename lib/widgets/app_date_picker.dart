import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/widgets/app_bottom_sheet.dart';

/// Shows a themed bottom-sheet calendar picker for selecting a single date.
Future<DateTime?> showAppDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return showModalBottomSheet<DateTime>(
    context: context,
    backgroundColor: AppColors.sheetBackground(context),
    barrierColor: isDark ? Colors.black.withValues(alpha: 0.7) : Colors.black54,
    shape: RoundedRectangleBorder(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      side: BorderSide(color: AppColors.cardBorder(context)),
    ),
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _AppDatePickerSheet(
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    ),
  );
}

/// Shows a themed bottom-sheet calendar picker for selecting a date range,
/// complete with quick period presets.
Future<DateTimeRange?> showAppDateRangePicker({
  required BuildContext context,
  required DateTime firstDate,
  required DateTime lastDate,
  DateTimeRange? initialDateRange,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return showModalBottomSheet<DateTimeRange>(
    context: context,
    backgroundColor: AppColors.sheetBackground(context),
    barrierColor: isDark ? Colors.black.withValues(alpha: 0.7) : Colors.black54,
    shape: RoundedRectangleBorder(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      side: BorderSide(color: AppColors.cardBorder(context)),
    ),
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _AppDateRangePickerSheet(
      firstDate: firstDate,
      lastDate: lastDate,
      initialDateRange: initialDateRange,
    ),
  );
}

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

DateTime _clampDate(DateTime d, DateTime min, DateTime max) {
  final clean = _dateOnly(d);
  final minClean = _dateOnly(min);
  final maxClean = _dateOnly(max);
  if (clean.isBefore(minClean)) return minClean;
  if (clean.isAfter(maxClean)) return maxClean;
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
    Navigator.of(context).pop(_clampDate(date, widget.firstDate, widget.lastDate));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final now = _dateOnly(DateTime.now());
    final yesterday = now.subtract(const Duration(days: 1));
    final canSelectToday =
        !now.isBefore(_dateOnly(widget.firstDate)) &&
        !now.isAfter(_dateOnly(widget.lastDate));
    final canSelectYesterday =
        !yesterday.isBefore(_dateOnly(widget.firstDate)) &&
        !yesterday.isAfter(_dateOnly(widget.lastDate));

    final formattedSelected = DateFormat('d MMMM yyyy', locale).format(_selected);

    return _PickerShell(
      title: l10n.datePickerSelectDate,
      subtitle: formattedSelected,
      presets: [
        if (canSelectToday)
          _PresetChip(
            label: l10n.dateToday,
            isSelected: _selected == now,
            onTap: () => _selectAndPop(now),
          ),
        if (canSelectYesterday)
          _PresetChip(
            label: l10n.dateYesterday,
            isSelected: _selected == yesterday,
            onTap: () => _selectAndPop(yesterday),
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
  late DateTime? _start;
  late DateTime? _end;
  late DateTime _displayedMonth;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialDateRange;
    if (initial != null) {
      _start = _clampDate(initial.start, widget.firstDate, widget.lastDate);
      _end = _clampDate(initial.end, widget.firstDate, widget.lastDate);
      if (_end!.isBefore(_start!)) {
        final tmp = _start;
        _start = _end;
        _end = tmp;
      }
      _displayedMonth = DateTime(_end!.year, _end!.month);
    } else {
      final now = _clampDate(DateTime.now(), widget.firstDate, widget.lastDate);
      _start = now;
      _end = now;
      _displayedMonth = DateTime(now.year, now.month);
    }
  }

  void _applyPreset(DateTime start, DateTime end) {
    AppHaptics.selection();
    final clampedStart = _clampDate(start, widget.firstDate, widget.lastDate);
    final clampedEnd = _clampDate(end, widget.firstDate, widget.lastDate);
    setState(() {
      _start = clampedStart;
      _end = clampedEnd;
      _displayedMonth = DateTime(clampedEnd.year, clampedEnd.month);
    });
  }

  void _onDayTap(DateTime day) {
    AppHaptics.selection();
    setState(() {
      if (_start == null || _end != null) {
        _start = day;
        _end = null;
      } else if (day.isBefore(_start!)) {
        _end = _start;
        _start = day;
      } else {
        _end = day;
      }
    });
  }

  bool _matchesPreset(DateTime start, DateTime end) {
    if (_start == null || _end == null) return false;
    return _start == _clampDate(start, widget.firstDate, widget.lastDate) &&
        _end == _clampDate(end, widget.firstDate, widget.lastDate);
  }

  String _formatRangeSubtitle(String locale) {
    if (_start == null) return '';
    final fmtSameYear = DateFormat('d MMM', locale);
    final fmtFull = DateFormat('d MMM yyyy', locale);
    final s = _start!;
    final e = _end;
    if (e == null || s == e) {
      return fmtFull.format(s);
    }
    if (s.year == e.year) {
      return '${fmtSameYear.format(s)} – ${fmtFull.format(e)}';
    }
    return '${fmtFull.format(s)} – ${fmtFull.format(e)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final now = _dateOnly(DateTime.now());

    final last7Start = now.subtract(const Duration(days: 6));
    final last30Start = now.subtract(const Duration(days: 29));
    final thisMonthStart = DateTime(now.year, now.month, 1);
    final thisMonthEnd = DateTime(now.year, now.month + 1, 0);
    final prevMonth = DateTime(now.year, now.month - 1, 1);
    final lastMonthEnd = DateTime(prevMonth.year, prevMonth.month + 1, 0);
    final thisYearStart = DateTime(now.year, 1, 1);

    return _PickerShell(
      title: l10n.datePickerSelectRange,
      subtitle: _formatRangeSubtitle(locale),
      presets: [
        _PresetChip(
          label: l10n.dateRangeLast7Days,
          isSelected: _matchesPreset(last7Start, now),
          onTap: () => _applyPreset(last7Start, now),
        ),
        _PresetChip(
          label: l10n.dateRangeLast30Days,
          isSelected: _matchesPreset(last30Start, now),
          onTap: () => _applyPreset(last30Start, now),
        ),
        _PresetChip(
          label: l10n.periodThisMonth,
          isSelected: _matchesPreset(thisMonthStart, thisMonthEnd),
          onTap: () => _applyPreset(thisMonthStart, thisMonthEnd),
        ),
        _PresetChip(
          label: l10n.periodLastMonth,
          isSelected: _matchesPreset(prevMonth, lastMonthEnd),
          onTap: () => _applyPreset(prevMonth, lastMonthEnd),
        ),
        _PresetChip(
          label: l10n.dateRangeThisYear,
          isSelected: _matchesPreset(thisYearStart, now),
          onTap: () => _applyPreset(thisYearStart, now),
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
      onApply: _start == null
          ? null
          : () {
              AppHaptics.light();
              final s = _start!;
              final e = _end ?? s;
              Navigator.of(context).pop(DateTimeRange(start: s, end: e));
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

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 10, 16, bottomPadding + 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Center(child: BottomSheetHandle()),
          const SizedBox(height: 12),
          Row(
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
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(
                          subtitle,
                          style: AppTextStyle.labelMd(
                            color: AppColors.onPrimaryContainer(context),
                          ).copyWith(fontFeatures: AppTextStyle.tabularFigures),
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
          if (presets.isNotEmpty) ...[
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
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
          Container(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest(context),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.outlineVariant(context)),
            ),
            child: calendar,
          ),
          const SizedBox(height: 16),
          SizedBox(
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
          child: Text(
            label,
            style: AppTextStyle.labelMd(color: fg),
          ),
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

    final rawMonthLabel = DateFormat('LLLL yyyy', locale).format(displayedMonth);
    final monthLabel = rawMonthLabel.isEmpty
        ? ''
        : rawMonthLabel[0].toUpperCase() + rawMonthLabel.substring(1);

    final prevMonth = DateTime(displayedMonth.year, displayedMonth.month - 1);
    final nextMonth = DateTime(displayedMonth.year, displayedMonth.month + 1);
    final minMonth = DateTime(firstDate.year, firstDate.month);
    final maxMonth = DateTime(lastDate.year, lastDate.month);
    final canGoPrev = !prevMonth.isBefore(minMonth);
    final canGoNext = !nextMonth.isAfter(maxMonth);

    // Weekday headers (Monday = 1 .. Sunday = 7)
    final mondayRef = DateTime(2024, 1, 1); // 2024-01-01 is Monday
    final weekdayFmt = DateFormat.E(locale);
    final weekdays = List.generate(7, (i) {
      final s = weekdayFmt.format(mondayRef.add(Duration(days: i)));
      return s.length > 2 ? s.substring(0, 2) : s;
    });

    final firstOfMonth = DateTime(displayedMonth.year, displayedMonth.month, 1);
    final leadingEmpty = (firstOfMonth.weekday - DateTime.monday) % 7;
    final daysInMonth =
        DateTime(displayedMonth.year, displayedMonth.month + 1, 0).day;
    final totalCells = ((leadingEmpty + daysInMonth + 6) ~/ 7) * 7;

    final today = _dateOnly(DateTime.now());
    final cleanFirst = _dateOnly(firstDate);
    final cleanLast = _dateOnly(lastDate);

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
              child: Text(
                monthLabel,
                textAlign: TextAlign.center,
                style: AppTextStyle.titleMd(color: onSurface),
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
                  child: Text(
                    w.toUpperCase(),
                    style: AppTextStyle.labelSm(color: muted),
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
            Positioned.fill(
              left: 18,
              child: ColoredBox(color: rangeFill),
            )
          else if (hasRangeSpan && isEnd)
            Positioned.fill(
              right: 18,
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
                    '$dayNumber',
                    style: AppTextStyle.bodyMd(
                      color: isDisabled
                          ? muted.withValues(alpha: 0.35)
                          : isEndpoint
                              ? onPrimary
                              : isToday
                                  ? primary
                                  : onSurface,
                    ).copyWith(
                      fontWeight:
                          isEndpoint || isToday ? FontWeight.w600 : null,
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
