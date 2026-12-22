import 'package:pecunia/styles/category_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/analytics.dart';
import 'package:pecunia/models/analytics_filter.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/analytics/analytics_controller.dart';
import 'package:pecunia/screen/analytics/analytics_palette.dart';
import 'package:pecunia/screen/analytics/widgets/analytics_category_item.dart';
import 'package:pecunia/screen/home/home_controller.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/widgets/empty_state_view.dart';

class AnalyticsCategoryList extends ConsumerStatefulWidget {
  const AnalyticsCategoryList({super.key, required this.bottomPadding});

  final double bottomPadding;

  @override
  ConsumerState<AnalyticsCategoryList> createState() =>
      _AnalyticsCategoryListState();
}

class _AnalyticsCategoryListState extends ConsumerState<AnalyticsCategoryList> {
  final _collapsed = <AnalyticsFilter>{};

  @override
  Widget build(BuildContext context) {
    final bottomPadding = widget.bottomPadding;
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(analyticsNotifierProvider);
    final category = state.category;
    final filter = state.filter;
    final isLoading = state.isLoading;
    final locale = Localizations.localeOf(context).toString();
    final periodStr = state.periodStr(locale);

    if (category.isEmpty && isLoading) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomPadding),
          child: const Center(
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        ),
      );
    }

    if (category.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomPadding),
          child: EmptyStateView(
            icon: Icons.analytics_outlined,
            title: l10n.analyticsCategoryEmpty(periodStr),
            subtitle: l10n.analyticsCategoryEmptyDesc,
            accentColor: AppColors.brandAccent(context),
          ),
        ),
      );
    }

    final split = filter == AnalyticsFilter.total;
    final totals = state.periodTotals;
    final roundUp = ref.watch(
      settingsNotifierProvider.select((s) => s.isRoundUp),
    );
    final symbol = ref.watch(
      homeNotifierProvider.select((s) => s.currentWallet?.currency?.symbol),
    );
    final slivers = <Widget>[];
    var offset = 0;
    final sections = split
        ? const [AnalyticsFilter.income, AnalyticsFilter.expenses]
        : [filter];
    for (final section in sections) {
      final income = section == AnalyticsFilter.income;
      bool matches(Analytics item) => (item.total > 0) == income;
      final rows = split ? category.where(matches).toList() : category;
      if (rows.isEmpty) continue;
      final sum = income ? totals.income : totals.expense.abs();
      // Keep selection indices unique and stable while either section is folded.
      final start = offset;
      offset += rows.length;
      if (split) {
        final collapsed = _collapsed.contains(section);
        slivers.add(
          SliverToBoxAdapter(
            child: _SectionHeader(
              section: section,
              amount: sum.formatCurrency(symbol, roundUp: roundUp),
              collapsed: collapsed,
              onTap: () => setState(() {
                if (collapsed) {
                  _collapsed.remove(section);
                } else {
                  _collapsed.add(section);
                }
              }),
            ),
          ),
        );
        if (collapsed) continue;
      }
      final palette = AnalyticsPalette.forFilter(section);
      slivers.add(
        SliverList.builder(
          itemCount: rows.length,
          itemBuilder: (_, index) {
            final analytics = rows[index];
            return AnalyticsCategoryItem(
              onTap: analytics.category?.id == null
                  ? null
                  : () {
                      final args = ref
                          .read(analyticsNotifierProvider.notifier)
                          .buildDetailsArgs(
                            analytics.category!.id,
                            section: section,
                          );
                      if (args != null) {
                        context.push(AppRoute.transactions.path, extra: args);
                      }
                    },
              analytics: analytics,
              index: start + index,
              totalSum: sum,
              categoryColor: analytics.category == null
                  ? AnalyticsPalette.colorAt(palette, index)
                  : CategoryColors.of(context, analytics.category),
              matchingSubcategories: state.childrenOf(analytics),
            );
          },
        ),
      );
    }
    return SliverPadding(
      padding: EdgeInsets.only(bottom: bottomPadding),
      sliver: SliverAnimatedOpacity(
        opacity: isLoading ? 0.55 : 1,
        duration: const Duration(milliseconds: 180),
        sliver: SliverMainAxisGroup(slivers: slivers),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.section,
    required this.amount,
    required this.collapsed,
    required this.onTap,
  });

  final AnalyticsFilter section;
  final String amount;
  final bool collapsed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final income = section == AnalyticsFilter.income;
    final color = income
        ? AppColors.incomeOnSurface(context)
        : AppColors.expenseAccent(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Semantics(
        header: true,
        button: true,
        expanded: !collapsed,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            child: Row(
              children: [
                Icon(
                  income ? Icons.south_west_rounded : Icons.north_east_rounded,
                  color: color,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    section.label(AppLocalizations.of(context)),
                    style: AppTextStyle.titleMd(color: color),
                  ),
                ),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(
                      amount,
                      style: AppTextStyle.monoMd(color: color),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  collapsed
                      ? Icons.expand_more_rounded
                      : Icons.expand_less_rounded,
                  color: color,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
