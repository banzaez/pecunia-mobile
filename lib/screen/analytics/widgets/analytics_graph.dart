import 'package:pecunia/styles/category_colors.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/analytics.dart';
import 'package:pecunia/models/analytics_filter.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/screen/analytics/analytics_controller.dart';
import 'package:pecunia/screen/analytics/analytics_palette.dart';
import 'package:pecunia/screen/analytics/analytics_share.dart';
import 'package:pecunia/screen/home/home_controller.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/util/ext_double.dart';

class AnalyticsGraph extends ConsumerStatefulWidget {
  const AnalyticsGraph({
    super.key,
    required this.data,
    required this.filter,
    required this.totalSum,
  });

  final List<Analytics> data;
  final AnalyticsFilter filter;
  final double totalSum;

  @override
  ConsumerState<AnalyticsGraph> createState() => _AnalyticsGraphState();
}

class _AnalyticsGraphState extends ConsumerState<AnalyticsGraph> {
  double? _oldValue;

  @override
  void didUpdateWidget(covariant AnalyticsGraph oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.totalSum != widget.totalSum) {
      _oldValue = oldWidget.totalSum;
    }
  }

  String _formatAmount(double value, bool isRoundUp, String? currencySymbol) =>
      value.formatCurrency(currencySymbol, roundUp: isRoundUp);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    final selectedIndex = ref.watch(selectedCategoryIndexProvider);
    final isRoundUp = ref.watch(
      settingsNotifierProvider.select((s) => s.isRoundUp),
    );
    final currencySymbol = ref.watch(
      homeNotifierProvider.select((s) => s.currentWallet?.currency?.symbol),
    );

    final bool hasSelection =
        selectedIndex != null &&
        selectedIndex >= 0 &&
        selectedIndex < widget.data.length;
    final String centerLabel = hasSelection
        ? (widget.data[selectedIndex].category?.localizedName(l10n) ?? '')
        : l10n.analyticsTotalPeriod;

    final double targetValue = hasSelection
        ? widget.data[selectedIndex].total
        : widget.totalSum;

    final double beginValue = hasSelection
        ? targetValue
        : (_oldValue ?? targetValue);

    final absTotal = widget.data.fold<double>(0.0, (s, e) => s + e.total.abs());
    final selectedPercent = (hasSelection && absTotal > 0)
        ? AnalyticsShare(Localizations.localeOf(context).toString())
              .format(targetValue.abs(), absTotal)
        : null;
    final selectedColor = hasSelection ? _color(selectedIndex) : null;

    return RepaintBoundary(
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              borderData: FlBorderData(show: false),
              sectionsSpace:
                  widget.data.any((item) => item.total.abs() < absTotal * 0.01)
                  ? 0
                  : 3,
              centerSpaceRadius: 62,
              startDegreeOffset: -90,
              pieTouchData: PieTouchData(
                touchCallback: (FlTouchEvent event, pieTouchResponse) {
                  if (!event.isInterestedForInteractions ||
                      pieTouchResponse == null ||
                      pieTouchResponse.touchedSection == null) {
                    return;
                  }
                  final touchedSectionIndex =
                      pieTouchResponse.touchedSection!.touchedSectionIndex;
                  if (touchedSectionIndex >= 0 &&
                      touchedSectionIndex < widget.data.length) {
                    if (event is FlTapUpEvent) {
                      AppHaptics.selection();
                      final current = ref.read(selectedCategoryIndexProvider);
                      ref
                          .read(selectedCategoryIndexProvider.notifier)
                          .setIndex(
                            current == touchedSectionIndex
                                ? null
                                : touchedSectionIndex,
                          );
                    }
                  }
                },
              ),
              sections: _graphItem(selectedIndex),
            ),
          ),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: hasSelection
                ? () {
                    AppHaptics.selection();
                    ref.read(selectedCategoryIndexProvider.notifier).reset();
                  }
                : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SizedBox(
                width: 112,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      centerLabel,
                      style: AppTextStyle.bodySm(
                        color: AppColors.onSurfaceVariant(context),
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    TweenAnimationBuilder<double>(
                      key: ValueKey(centerLabel),
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOutCubic,
                      tween: Tween<double>(begin: beginValue, end: targetValue),
                      builder: (context, value, child) {
                        return FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            _formatAmount(value, isRoundUp, currencySymbol),
                            style: AppTextStyle.headlineMd(
                              color: AppColors.onSurface(context),
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                          ),
                        );
                      },
                    ),
                    if (selectedPercent != null && selectedColor != null) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: selectedColor.withValues(alpha: 0.14),
                          borderRadius: AppRadius.fullAll,
                        ),
                        child: Text(
                          selectedPercent,
                          style: AppTextStyle.labelSm(color: selectedColor),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _color(int index) {
    final category = widget.data[index].category;
    return category == null
        ? AnalyticsPalette.colorAt(
            AnalyticsPalette.forFilter(widget.filter),
            index,
          )
        : CategoryColors.of(context, category);
  }

  List<PieChartSectionData> _graphItem(int? selectedIndex) {
    final hasSelection = selectedIndex != null;

    return List.generate(widget.data.length, (index) {
      final color = _color(index);
      final item = widget.data[index];
      final isTouched = index == selectedIndex;
      final radius = isTouched ? 27.0 : 21.0;
      final alpha = isTouched ? 1.0 : (hasSelection ? 0.45 : 0.92);

      return PieChartSectionData(
        color: color.withValues(alpha: alpha),
        showTitle: false,
        radius: radius,
        value: item.total.abs(),
      );
    });
  }
}
