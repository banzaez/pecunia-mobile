part of '../app_date_picker.dart';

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

