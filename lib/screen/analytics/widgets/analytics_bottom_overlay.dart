import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/analytics_filter.dart';
import 'package:pecunia/screen/analytics/analytics_controller.dart';
import 'package:pecunia/screen/analytics/analytics_bottom_layout.dart';
import 'package:pecunia/screen/analytics/analytics_screen.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/widgets/fields/app_switch.dart';
import 'package:pecunia/widgets/fields/pick_date/pick_date.dart';

enum _PeriodTab { day, month, year, custom }

class AnalyticsBottomOverlay extends ConsumerWidget {
  const AnalyticsBottomOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final filter = ref.watch(analyticsNotifierProvider.select((s) => s.filter));
    final date = ref.watch(analyticsNotifierProvider.select((s) => s.date));
    final period = ref.watch(analyticsNotifierProvider.select((s) => s.period));
    final customRange = ref.watch(
      analyticsNotifierProvider.select((s) => s.customRange),
    );
    final valuesYear = ref.watch(
      analyticsNotifierProvider.select((s) => s.valuesYear),
    );
    final valuesMonth = ref.watch(
      analyticsNotifierProvider.select((s) => s.valuesMonth),
    );
    final valuesDay = ref.watch(
      analyticsNotifierProvider.select((s) => s.valuesDay),
    );
    final baseColor = AppColors.overlayBase(context);
    final panelColor = AppColors.panel(context);

    final activeTab = customRange != null
        ? _PeriodTab.custom
        : switch (period) {
            DateType.year => _PeriodTab.year,
            DateType.month => _PeriodTab.month,
            DateType.day || DateType.hour || DateType.minute => _PeriodTab.day,
          };

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [baseColor.withValues(alpha: 0.0), panelColor],
            ),
          ),
          child: const SizedBox(height: 20, width: double.infinity),
        ),
        ColoredBox(
          color: panelColor,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              0,
              16,
              AnalyticsBottomLayout.panelPadding +
                  AnalyticsBottomLayout.bottomInset(context),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppSwitch(
                  onChange: (value) => ref
                      .read(analyticsNotifierProvider.notifier)
                      .setFilter(value),
                  values: List.generate(
                    AnalyticsFilter.values.length,
                    (i) => AppSwitchValue(
                      label: AnalyticsFilter.values[i].label(l10n),
                      value: AnalyticsFilter.values[i],
                      color: i == 0
                          ? AppColors.incomeOnSurface(context)
                          : i == 1
                          ? AppColors.expenseAccent(context)
                          : AppColors.brandAccent(context),
                    ),
                  ),
                  value: filter,
                ),
                AppSpaces.v10,
                AppSwitch<_PeriodTab>(
                  onChange: (tab) {
                    AppHaptics.selection();
                    switch (tab) {
                      case _PeriodTab.day:
                        ref
                            .read(analyticsNotifierProvider.notifier)
                            .setDate(date, DateType.day);
                      case _PeriodTab.month:
                        ref
                            .read(analyticsNotifierProvider.notifier)
                            .setDate(date, DateType.month);
                      case _PeriodTab.year:
                        ref
                            .read(analyticsNotifierProvider.notifier)
                            .setDate(date, DateType.year);
                      case _PeriodTab.custom:
                        pickAnalyticsDate(context, ref);
                    }
                  },
                  values: [
                    AppSwitchValue(
                      label: l10n.analyticsPeriodDay,
                      value: _PeriodTab.day,
                    ),
                    AppSwitchValue(
                      label: l10n.analyticsPeriodMonth,
                      value: _PeriodTab.month,
                    ),
                    AppSwitchValue(
                      label: l10n.analyticsPeriodYear,
                      value: _PeriodTab.year,
                    ),
                    AppSwitchValue(
                      label: l10n.periodCustom,
                      value: _PeriodTab.custom,
                    ),
                  ],
                  value: activeTab,
                ),
                AppSpaces.v12,
                AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  child: customRange != null
                      ? _CustomRangeBar(
                          range: customRange,
                          onPick: () => pickAnalyticsDate(context, ref),
                          onShift: (delta) {
                            AppHaptics.selection();
                            ref
                                .read(analyticsNotifierProvider.notifier)
                                .shiftPeriod(delta);
                          },
                        )
                      : PickDate(
                          onChanged: (value, type) {
                            if (value == null) return;
                            ref
                                .read(analyticsNotifierProvider.notifier)
                                .setDate(value, type);
                          },
                          initDate: date,
                          enableTime: false,
                          isYearSelected: period == DateType.year,
                          isMonthSelected: period == DateType.month,
                          isDaySelected: period == DateType.day,
                          valuesYear: valuesYear,
                          valuesMonth: valuesMonth,
                          valuesDay: valuesDay,
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CustomRangeBar extends StatelessWidget {
  const _CustomRangeBar({
    required this.range,
    required this.onPick,
    required this.onShift,
  });

  final DateTimeRange range;
  final VoidCallback onPick;
  final ValueChanged<int> onShift;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final accent = AppColors.brandAccent(context);

    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated(context),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: accent.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          IconButton(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            constraints: const BoxConstraints(minWidth: 42, minHeight: 42),
            icon: const Icon(Icons.chevron_left_rounded, size: 20),
            tooltip: l10n.analyticsPrevPeriod,
            onPressed: () => onShift(-1),
          ),
          Expanded(
            child: InkWell(
              onTap: onPick,
              borderRadius: BorderRadius.circular(16),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.date_range_rounded, size: 16, color: accent),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        '${range.start.formatDDMMM} – ${range.end.formatDDMMM}',
                        style: AppTextStyle.text15w600(color: accent),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            constraints: const BoxConstraints(minWidth: 42, minHeight: 42),
            icon: const Icon(Icons.chevron_right_rounded, size: 20),
            tooltip: l10n.analyticsNextPeriod,
            onPressed: () => onShift(1),
          ),
        ],
      ),
    );
  }
}
