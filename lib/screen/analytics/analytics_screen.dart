import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/screen/analytics/analytics_controller.dart';
import 'package:pecunia/screen/analytics/widgets/analytics_bottom_overlay.dart';
import 'package:pecunia/screen/analytics/widgets/analytics_category_list.dart';
import 'package:pecunia/screen/analytics/widgets/analytics_top_overlay.dart';
import 'package:pecunia/screen/home/widgets/home_header_button.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/widgets/fields/pick_date/pick_date_type.dart';
import 'package:pecunia/widgets/provider_error_listener.dart';

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  Future<void> _pickDate(BuildContext context, WidgetRef ref) async {
    final current = ref.read(analyticsNotifierProvider).date;
    final period = ref.read(analyticsNotifierProvider).period;
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 5, 12, 31),
    );
    if (picked != null && context.mounted) {
      ref.read(analyticsNotifierProvider.notifier).setDate(
        picked,
        period == DateType.hour || period == DateType.minute
            ? DateType.day
            : period,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);

    listenProviderError(
      ref,
      context,
      provider: analyticsNotifierProvider,
      selectError: (state) => (state as AnalyticsState?)?.error,
      clearError: () =>
          ref.read(analyticsNotifierProvider.notifier).clearError(),
    );

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        leadingWidth: 64,
        leading: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: Center(
            child: HomeHeaderButton(
              icon: Icons.chevron_left_rounded,
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: () => context.pop(),
            ),
          ),
        ),
        title: Text(
          l10n.analyticsTitle,
          style: AppTextStyle.text18w700(color: titleColor).copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Center(
              child: HomeHeaderButton(
                icon: Icons.calendar_today_rounded,
                tooltip: l10n.periodCustom,
                onPressed: () => _pickDate(context, ref),
              ),
            ),
          ),
        ],
      ),
      body: const AnalyticsScreenBody(),
    );
  }
}

class AnalyticsScreenBody extends ConsumerWidget {
  const AnalyticsScreenBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasCategories = ref.watch(
      analyticsNotifierProvider.select((s) => s.category.isNotEmpty),
    );

    const topFadeHeight = 16.0;
    const graphHeight = 216.0;
    const topBarHeight = 52.0;

    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: FocusTraversalOrder(
                    order: const NumericFocusOrder(2),
                    child: CustomScrollView(
                      clipBehavior: Clip.none,
                      slivers: [
                        const SliverToBoxAdapter(
                          child: SizedBox(height: topBarHeight),
                        ),
                        if (hasCategories)
                          const SliverToBoxAdapter(
                            child: AnalyticsGraphSection(
                              graphHeight: graphHeight,
                            ),
                          ),
                        const AnalyticsCategoryList(
                          bottomPadding: 12,
                        ),
                      ],
                    ),
                  ),
                ),
                const Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  child: FocusTraversalOrder(
                    order: NumericFocusOrder(1),
                    child: AnalyticsTopOverlay(
                      fadeHeight: topFadeHeight,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const FocusTraversalOrder(
            order: NumericFocusOrder(3),
            child: AnalyticsBottomOverlay(),
          ),
        ],
      ),
    );
  }
}
