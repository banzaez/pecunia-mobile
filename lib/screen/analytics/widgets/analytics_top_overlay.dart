import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/screen/analytics/analytics_controller.dart';
import 'package:pecunia/screen/analytics/analytics_palette.dart';
import 'package:pecunia/screen/analytics/widgets/analytics_graph.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_haptics.dart';

class AnalyticsGraphSection extends ConsumerWidget {
  const AnalyticsGraphSection({super.key, this.graphHeight = 192});

  final double graphHeight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final category = ref.watch(
      analyticsNotifierProvider.select((s) => s.category),
    );
    if (category.isEmpty) {
      return const SizedBox.shrink();
    }

    final filter = ref.watch(analyticsNotifierProvider.select((s) => s.filter));
    final total = ref.watch(analyticsNotifierProvider.select((s) => s.total));
    final isLoading = ref.watch(
      analyticsNotifierProvider.select((s) => s.isLoading),
    );
    final palette = AnalyticsPalette.forFilter(filter);
    final absTotal = category.fold<double>(0.0, (s, e) => s + e.total.abs());

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest(context),
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.outlineVariant(context)),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                filter.label(l10n),
                style: AppTextStyle.titleMd(
                  color: AppColors.onSurface(context),
                ),
              ),
              Text(
                '${l10n.categoriesTitle}: ${category.length}',
                style: AppTextStyle.bodySm(
                  color: AppColors.onSurfaceVariant(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: graphHeight,
            width: graphHeight,
            child: AnimatedOpacity(
              opacity: isLoading ? 0.55 : 1.0,
              duration: const Duration(milliseconds: 180),
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onHorizontalDragEnd: (details) {
                  if (details.primaryVelocity == null) return;
                  if (details.primaryVelocity! < 0) {
                    AppHaptics.selection();
                    ref.read(analyticsNotifierProvider.notifier).shiftPeriod(1);
                  } else if (details.primaryVelocity! > 0) {
                    AppHaptics.selection();
                    ref
                        .read(analyticsNotifierProvider.notifier)
                        .shiftPeriod(-1);
                  }
                },
                child: AnalyticsGraph(
                  data: category,
                  filter: filter,
                  totalSum: total,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 14,
            runSpacing: 6,
            children: List.generate(category.length > 4 ? 4 : category.length, (
              i,
            ) {
              final item = category[i];
              final color = AnalyticsPalette.colorAt(palette, i);
              final pct = absTotal > 0
                  ? (item.total.abs() / absTotal * 100).round()
                  : 0;
              final name = item.category?.localizedName(l10n) ?? '';
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '$name $pct%',
                    style: AppTextStyle.bodySm(
                      color: AppColors.onSurfaceVariant(context),
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}
