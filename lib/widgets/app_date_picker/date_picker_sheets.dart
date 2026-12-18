part of '../app_date_picker.dart';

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

