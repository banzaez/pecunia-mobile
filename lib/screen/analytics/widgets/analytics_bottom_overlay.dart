import 'dart:ui';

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
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/widgets/fields/pick_date/pick_date.dart';

enum _PeriodTab { day, month, year, custom }

class AnalyticsBottomOverlay extends ConsumerWidget {
  const AnalyticsBottomOverlay({super.key});

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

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

    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        AnalyticsBottomLayout.bottomInset(context) + 12,
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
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
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: ColoredBox(
              color: AppColors.surfaceContainerLowest(
                context,
              ).withValues(alpha: 0.95),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Row 1: AnalyticsFilter (Expenses / Income / Total)
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow(context),
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: Row(
                        children: AnalyticsFilter.values.map((item) {
                          final isSelected = item == filter;
                          return Expanded(
                            child: Material(
                              color: isSelected ? primary : Colors.transparent,
                              borderRadius: BorderRadius.circular(9999),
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
                    const SizedBox(height: 8),
                    // Row 2: Period Granularity + Date Stepper
                    Row(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                _GranularityPill(
                                  label: l10n.analyticsPeriodDay,
                                  isSelected: activeTab == _PeriodTab.day,
                                  onTap: () {
                                    AppHaptics.selection();
                                    ref
                                        .read(
                                          analyticsNotifierProvider.notifier,
                                        )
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
                                        .read(
                                          analyticsNotifierProvider.notifier,
                                        )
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
                                        .read(
                                          analyticsNotifierProvider.notifier,
                                        )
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
                        Row(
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
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: Text(
                                customRange != null
                                    ? '${customRange.start.formatDDMMM} – ${customRange.end.formatDDMMM}'
                                    : periodStr,
                                style: AppTextStyle.labelMd(
                                  color: onSurface,
                                ).copyWith(
                                  fontFeatures: AppTextStyle.tabularFigures,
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
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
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
      borderRadius: BorderRadius.circular(9999),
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
        borderRadius: BorderRadius.circular(9999),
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
