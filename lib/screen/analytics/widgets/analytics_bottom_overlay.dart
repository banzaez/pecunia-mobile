import 'dart:math' as math;
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/analytics_filter.dart';
import 'package:pecunia/screen/analytics/analytics_controller.dart';
import 'package:pecunia/screen/analytics/analytics_bottom_layout.dart';
import 'package:pecunia/screen/analytics/analytics_screen.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/widgets/app_bottom_sheet.dart';
import 'package:pecunia/widgets/fields/pick_date/pick_date.dart';
import 'package:pecunia/widgets/fields/pick_date/pick_date_value.dart';

enum _PeriodTab { day, month, year, custom }

class AnalyticsBottomOverlay extends ConsumerWidget {
  const AnalyticsBottomOverlay({super.key, this.embedded = false});

  final bool embedded;

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  void _openPeriodPicker(
    BuildContext context,
    WidgetRef ref, {
    required _PeriodTab activeTab,
    required DateTime date,
  }) {
    if (activeTab == _PeriodTab.custom) {
      pickAnalyticsDate(context, ref);
      return;
    }

    final state = ref.read(analyticsNotifierProvider);
    final notifier = ref.read(analyticsNotifierProvider.notifier);

    final (
      DateType targetType,
      String format,
      List<int> values,
      int current,
    ) = switch (activeTab) {
      _PeriodTab.year => (
        DateType.year,
        'yyyy',
        state.valuesYear.isNotEmpty
            ? (List<int>.from(state.valuesYear)..sort((a, b) => b.compareTo(a)))
            : [date.year],
        date.year,
      ),
      _PeriodTab.month => (
        DateType.month,
        'MMMM',
        state.valuesMonth.isNotEmpty
            ? (List<int>.from(state.valuesMonth)..sort())
            : List.generate(12, (i) => i + 1),
        date.month,
      ),
      _PeriodTab.day => (
        DateType.day,
        'dd',
        state.valuesDay.isNotEmpty
            ? (List<int>.from(state.valuesDay)..sort())
            : List.generate(date.daysInMonth, (i) => i + 1),
        date.day,
      ),
      _PeriodTab.custom => throw StateError('Handled above'),
    };

    appBottomSheet(
      context,
      SizedBox(
        width: double.infinity,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 8),
          child: Wrap(
            alignment: WrapAlignment.center,
            children: [
              for (final val in values)
                PickDateValue(
                  date: _dateForValue(date, targetType, val),
                  format: format,
                  isSelected: val == current,
                  onTap: (picked) => notifier.setDate(picked, targetType),
                ),
            ],
          ),
        ),
      ),
    );
  }

  DateTime _dateForValue(DateTime current, DateType type, int value) {
    final targetYear = type == DateType.year ? value : current.year;
    final targetMonth = type == DateType.month ? value : current.month;
    final maxDay = DateTime(targetYear, targetMonth + 1, 0).day;
    final targetDay = type == DateType.day
        ? value
        : math.min(current.day, maxDay);
    return DateTime(targetYear, targetMonth, targetDay);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = Localizations.localeOf(context).toString();
    final filter = ref.watch(analyticsNotifierProvider.select((s) => s.filter));
    final date = ref.watch(analyticsNotifierProvider.select((s) => s.date));
    final period = ref.watch(analyticsNotifierProvider.select((s) => s.period));
    final customRange = ref.watch(
      analyticsNotifierProvider.select((s) => s.customRange),
    );
    final periodStr = _capitalize(
      ref.watch(analyticsNotifierProvider.select((s) => s.periodStr(locale))),
    );

    final activeTab = customRange != null
        ? _PeriodTab.custom
        : switch (period) {
            DateType.year => _PeriodTab.year,
            DateType.month => _PeriodTab.month,
            DateType.day || DateType.hour || DateType.minute => _PeriodTab.day,
          };

    final primary = AppColors.primary(context);
    final onPrimary = AppColors.onPrimary(context);
    final onSurface = AppColors.onSurface(context);
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);

    final card = Container(
      decoration: BoxDecoration(
        borderRadius: AppRadius.xlAll,
        border: Border.all(color: AppColors.outlineVariant(context)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.36 : 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: AppRadius.xlAll,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: ColoredBox(
            color: AppColors.surfaceContainerLowest(context)
                .withValues(alpha: 0.95),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Row 1: AnalyticsFilter (Expenses / Income / Total)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow(context),
                        borderRadius: AppRadius.fullAll,
                      ),
                      child: Row(
                        children: AnalyticsFilter.values.map((item) {
                          final isSelected = item == filter;
                          return Expanded(
                            child: Material(
                              color: isSelected ? primary : Colors.transparent,
                              borderRadius: AppRadius.fullAll,
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: () {
                                  AppHaptics.selection();
                                  ref
                                      .read(analyticsNotifierProvider.notifier)
                                      .setFilter(item);
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 6,
                                    horizontal: 6,
                                  ),
                                  child: Text(
                                    item.label(l10n),
                                    textAlign: TextAlign.center,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyle.labelMd(
                                      color: isSelected
                                          ? onPrimary
                                          : onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Row 2: Period Granularity + Date Stepper
                  Row(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.only(left: 12),
                          child: Row(
                            children: [
                              _GranularityPill(
                                label: l10n.analyticsPeriodDay,
                                isSelected: activeTab == _PeriodTab.day,
                                onTap: () {
                                  AppHaptics.selection();
                                  ref
                                      .read(analyticsNotifierProvider.notifier)
                                      .setDate(date, DateType.day);
                                },
                              ),
                              const SizedBox(width: 4),
                              _GranularityPill(
                                label: l10n.analyticsPeriodMonth,
                                isSelected: activeTab == _PeriodTab.month,
                                onTap: () {
                                  AppHaptics.selection();
                                  ref
                                      .read(analyticsNotifierProvider.notifier)
                                      .setDate(date, DateType.month);
                                },
                              ),
                              const SizedBox(width: 4),
                              _GranularityPill(
                                label: l10n.analyticsPeriodYear,
                                isSelected: activeTab == _PeriodTab.year,
                                onTap: () {
                                  AppHaptics.selection();
                                  ref
                                      .read(analyticsNotifierProvider.notifier)
                                      .setDate(date, DateType.year);
                                },
                              ),
                              const SizedBox(width: 4),
                              _GranularityPill(
                                label: l10n.periodCustom,
                                isSelected: activeTab == _PeriodTab.custom,
                                onTap: () {
                                  AppHaptics.selection();
                                  pickAnalyticsDate(context, ref);
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        flex: 2,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _StepperButton(
                                icon: Icons.chevron_left_rounded,
                                tooltip: l10n.analyticsPrevPeriod,
                                onTap: () {
                                  AppHaptics.selection();
                                  ref
                                      .read(analyticsNotifierProvider.notifier)
                                      .shiftPeriod(-1);
                                },
                              ),
                              Flexible(
                                child: Material(
                                  color: Colors.transparent,
                                  borderRadius: AppRadius.baseAll,
                                  clipBehavior: Clip.antiAlias,
                                  child: InkWell(
                                    onTap: () {
                                      AppHaptics.selection();
                                      _openPeriodPicker(
                                        context,
                                        ref,
                                        activeTab: activeTab,
                                        date: date,
                                      );
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 6,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              periodStr,
                                              textAlign: TextAlign.center,
                                              style:
                                                  AppTextStyle.labelMd(
                                                    color: onSurface,
                                                  ).copyWith(
                                                    fontFeatures: AppTextStyle
                                                        .tabularFigures,
                                                  ),
                                            ),
                                          ),
                                          const SizedBox(width: 2),
                                          Icon(
                                            Icons.keyboard_arrow_down_rounded,
                                            size: 16,
                                            color: onSurfaceVariant,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              _StepperButton(
                                icon: Icons.chevron_right_rounded,
                                tooltip: l10n.analyticsNextPeriod,
                                onTap: () {
                                  AppHaptics.selection();
                                  ref
                                      .read(analyticsNotifierProvider.notifier)
                                      .shiftPeriod(1);
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (embedded) return card;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        AnalyticsBottomLayout.bottomInset(context) + 12,
      ),
      child: card,
    );
  }
}

class _GranularityPill extends StatelessWidget {
  const _GranularityPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected
          ? AppColors.inverseSurface(context)
          : Colors.transparent,
      borderRadius: AppRadius.fullAll,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          child: Text(
            label,
            style: AppTextStyle.labelSm(
              color: isSelected
                  ? AppColors.inverseOnSurface(context)
                  : AppColors.onSurfaceVariant(context),
            ),
          ),
        ),
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.fullAll,
        child: SizedBox(
          width: 28,
          height: 28,
          child: Icon(
            icon,
            size: 18,
            color: AppColors.onSurfaceVariant(context),
          ),
        ),
      ),
    );
  }
}
