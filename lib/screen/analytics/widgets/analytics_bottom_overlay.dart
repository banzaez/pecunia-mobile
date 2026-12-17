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
import 'package:pecunia/widgets/app_date_picker.dart';
import 'package:pecunia/widgets/fields/pick_date/pick_date_type.dart';

enum _PeriodTab { day, month, year, custom }

class AnalyticsBottomOverlay extends ConsumerWidget {
  const AnalyticsBottomOverlay({super.key, this.embedded = false});

  final bool embedded;

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

  Future<void> _openPeriodPicker(
    BuildContext context,
    WidgetRef ref, {
    required _PeriodTab activeTab,
    required DateTime date,
  }) async {
    final notifier = ref.read(analyticsNotifierProvider.notifier);
    switch (activeTab) {
      case _PeriodTab.custom:
        await pickAnalyticsDate(context, ref);
      case _PeriodTab.day:
        final picked = await showAppDatePicker(
          context: context,
          initialDate: date,
        );
        if (picked != null && context.mounted) {
          notifier.setDate(picked, DateType.day);
        }
      case _PeriodTab.month:
        final picked = await showAppMonthPicker(
          context: context,
          initialDate: date,
        );
        if (picked != null && context.mounted) {
          notifier.setDate(picked, DateType.month);
        }
      case _PeriodTab.year:
        final picked = await showAppYearPicker(
          context: context,
          initialDate: date,
        );
        if (picked != null && context.mounted) {
          notifier.setDate(picked, DateType.year);
        }
    }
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
                  // Row 1: Period Granularity (full width so all options are visible)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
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
                        const SizedBox(width: 6),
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
                        const SizedBox(width: 6),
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
                        const SizedBox(width: 6),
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
                  const SizedBox(height: 8),
                  // Row 2: Period selector button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Material(
                      color: AppColors.surfaceContainerLow(context),
                      shape: StadiumBorder(
                        side: BorderSide(
                          color: AppColors.outlineVariant(context),
                        ),
                      ),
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
                            horizontal: 14,
                            vertical: 8,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.calendar_today_rounded,
                                size: 15,
                                color: onSurfaceVariant,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  periodStr,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyle.labelMd(color: onSurface)
                                      .copyWith(
                                        fontFeatures:
                                            AppTextStyle.tabularFigures,
                                      ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 18,
                                color: onSurfaceVariant,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Row 3: AnalyticsFilter (Expenses / Income / Total)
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
