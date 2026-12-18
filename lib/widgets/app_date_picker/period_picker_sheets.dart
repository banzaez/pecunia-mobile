part of '../app_date_picker.dart';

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
