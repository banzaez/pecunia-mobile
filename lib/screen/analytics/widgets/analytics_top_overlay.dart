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
import 'package:pecunia/screen/analytics/analytics_share.dart';
import 'package:pecunia/screen/analytics/widgets/analytics_graph.dart';
import 'package:pecunia/screen/home/home_controller.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/styles/category_colors.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/util/ext_double.dart';

class AnalyticsGraphSection extends ConsumerStatefulWidget {
  const AnalyticsGraphSection({super.key, this.graphHeight = 192});

  final double graphHeight;

  @override
  ConsumerState<AnalyticsGraphSection> createState() => _ChartState();
}

class _ChartState extends ConsumerState<AnalyticsGraphSection> {
  bool bars = false;
  @override
  Widget build(BuildContext context) {
    final graphHeight = widget.graphHeight;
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
    final share = AnalyticsShare(Localizations.localeOf(context).toString());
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
      child: filter == AnalyticsFilter.total
          ? const _PeriodSummary()
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  spacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    IconButton(
                      tooltip: l10n.uxChart,
                      onPressed: () => setState(() => bars = !bars),
                      icon: Icon(
                        bars ? Icons.pie_chart_outline : Icons.bar_chart,
                      ),
                    ),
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
                if (bars)
                  for (final item in category)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        '${item.category?.localizedName(l10n) ?? ""} · ${item.total.abs().formatCurrency(ref.watch(homeNotifierProvider.select((s) => s.currentWallet?.currency?.symbol)))}',
                      ),
                      subtitle: LinearProgressIndicator(
                        value: absTotal == 0 ? 0 : item.total.abs() / absTotal,
                        color: CategoryColors.of(context, item.category),
                      ),
                      onTap: () {
                        final args = ref
                            .read(analyticsNotifierProvider.notifier)
                            .buildDetailsArgs(
                              item.category?.id ?? 0,
                              section: filter,
                            );
                        if (args != null) {
                          context.push(AppRoute.transactions.path, extra: args);
                        }
                      },
                    )
                else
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
                            ref
                                .read(analyticsNotifierProvider.notifier)
                                .shiftPeriod(1);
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
                if (!bars)
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 14,
                    runSpacing: 6,
                    children: List.generate(
                      category.length > 4 ? 4 : category.length,
                      (i) {
                        final item = category[i];
                        final color = item.category == null
                            ? AnalyticsPalette.colorAt(palette, i)
                            : CategoryColors.of(context, item.category);
                        final pct = share.format(item.total.abs(), absTotal);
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
                              '$name $pct',
                              style: AppTextStyle.bodySm(
                                color: AppColors.onSurfaceVariant(context),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
              ],
            ),
    );
  }
}

typedef _Segment = ({String name, double amount, Color color, Analytics? row});

/// The query returns categories in descending order of absolute amount.
List<_Segment> _segments(
  BuildContext context,
  Iterable<Analytics> categories,
  AppLocalizations l10n,
  Color accent,
  Color surface,
) {
  final rows = categories.toList();
  final groupRest = rows.length > 4;
  final visible = groupRest ? 3 : rows.length;
  Color shade(int index) => Color.lerp(accent, surface, index * 0.20)!;
  return [
    for (var i = 0; i < visible; i++)
      (
        row: rows[i],
        name: rows[i].category?.localizedName(l10n) ?? l10n.shopOther,
        amount: rows[i].total.abs(),
        color: CategoryColors.of(context, rows[i].category),
      ),
    if (groupRest)
      (
        row: null,
        name: '${l10n.shopOther} (${rows.length - visible})',
        amount: rows
            .skip(visible)
            .fold<double>(0, (sum, row) => sum + row.total.abs()),
        color: shade(visible),
      ),
  ];
}

class _PeriodSummary extends ConsumerStatefulWidget {
  const _PeriodSummary();

  @override
  ConsumerState<_PeriodSummary> createState() => _PeriodSummaryState();
}

class _PeriodSummaryState extends ConsumerState<_PeriodSummary> {
  Analytics? _expanded;
  final _openMetrics = <bool>{};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(analyticsNotifierProvider);
    final symbol = ref.watch(
      homeNotifierProvider.select((s) => s.currentWallet?.currency?.symbol),
    );
    final roundUp = ref.watch(
      settingsNotifierProvider.select((s) => s.isRoundUp),
    );
    final totals = state.periodTotals;
    final incomeColor = AppColors.incomeOnSurface(context);
    final expenseColor = AppColors.expenseAccent(context);
    final muted = AppColors.onSurfaceVariant(context);
    final surface = AppColors.surfaceContainerLowest(context);
    final incomes = _segments(
      context,
      state.category.where((c) => c.total > 0),
      l10n,
      incomeColor,
      surface,
    );
    final expenses = _segments(
      context,
      state.category.where((c) => c.total < 0),
      l10n,
      expenseColor,
      surface,
    );
    final locale = Localizations.localeOf(context).toString();
    final share = AnalyticsShare(locale);
    // Round once so the two displayed shares always add up to 100%.
    final incomeTenths = (totals.incomeShare * 1000).round();
    String money(double value) => value.abs().formatCurrency(
      symbol,
      roundUp: roundUp,
      sign: value < 0 ? '−' : null,
    );
    Widget line(
      String name,
      double amount,
      double parent,
      Color color, {
      Color? dot,
      bool? expanded,
    }) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            if (dot != null)
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
              )
            else
              const SizedBox(width: 9),
            const SizedBox(width: 8),
            Expanded(
              flex: 5,
              child: Row(
                children: [
                  if (dot == null) ...[
                    Container(
                      width: 2,
                      height: 16,
                      color: color.withValues(alpha: 0.35),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      name,
                      style: AppTextStyle.bodySm(
                        color: dot == null
                            ? muted
                            : AppColors.onSurface(context),
                      ),
                    ),
                  ),
                  if (expanded != null)
                    Icon(
                      expanded
                          ? Icons.expand_less_rounded
                          : Icons.expand_more_rounded,
                      size: 16,
                      color: muted,
                    ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            SizedBox(
              width: MediaQuery.textScalerOf(context).scale(50),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  share.format(amount, parent),
                  style: AppTextStyle.labelMd(color: color)
                      .copyWith(fontFeatures: AppTextStyle.tabularFigures),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              flex: 3,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  money(amount),
                  style: AppTextStyle.bodySm(color: muted)
                      .copyWith(fontFeatures: AppTextStyle.tabularFigures),
                ),
              ),
            ),
          ],
        ),
      );
    }

    Widget breakdown(_Segment segment, double parent, Color color) {
      final row = segment.row;
      final children = row == null
          ? const <Analytics>[]
          : state.childrenOf(row);
      if (children.isEmpty) {
        return line(
          segment.name,
          segment.amount,
          parent,
          color,
          dot: segment.color,
        );
      }
      final open = _expanded == row;
      return Column(
        children: [
          Semantics(
            button: true,
            expanded: open,
            child: InkWell(
              onTap: () => setState(() => _expanded = open ? null : row),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 36),
                child: line(
                  segment.name,
                  segment.amount,
                  parent,
                  color,
                  dot: segment.color,
                  expanded: open,
                ),
              ),
            ),
          ),
          if (open)
            for (final child in children)
              line(
                child.category?.localizedName(l10n) ?? l10n.loanNotSet,
                child.total.abs(),
                segment.amount,
                color,
              ),
        ],
      );
    }

    Widget metric(
      bool income,
      String label,
      double amount,
      int tenths,
      Color color,
      List<_Segment> segments,
    ) {
      final open = _openMetrics.contains(income);
      return Column(
        children: [
          Semantics(
            button: segments.isNotEmpty,
            expanded: segments.isEmpty ? null : open,
            child: InkWell(
              onTap: segments.isEmpty
                  ? null
                  : () => setState(() {
                      if (open) {
                        _openMetrics.remove(income);
                      } else {
                        _openMetrics.add(income);
                      }
                    }),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Wrap(
                        spacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            label,
                            style: AppTextStyle.titleMd(color: color),
                          ),
                          Text(
                            share.format(
                              amount,
                              totals.turnover,
                              tenths: tenths,
                            ),
                            style: AppTextStyle.labelMd(color: color),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      flex: 2,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerEnd,
                        child: Text(
                          money(amount),
                          style: AppTextStyle.monoMd(color: color),
                        ),
                      ),
                    ),
                    if (segments.isNotEmpty)
                      Icon(
                        open
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                        color: muted,
                        size: 20,
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (open)
            for (final segment in segments) breakdown(segment, amount, color),
        ],
      );
    }

    return GestureDetector(
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        if (velocity.abs() > 120) {
          ref
              .read(analyticsNotifierProvider.notifier)
              .shiftPeriod(velocity < 0 ? 1 : -1);
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.analyticsTotalPeriod,
            style: AppTextStyle.labelMd(
              color: AppColors.onSurfaceVariant(context),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              money(state.total),
              style: AppTextStyle.displayLgMobile(
                color: AppColors.onSurface(context),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            '${l10n.analyticsTurnover} · ${money(totals.turnover)}',
            style: AppTextStyle.bodySm(color: muted),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: AppRadius.fullAll,
            child: SizedBox(
              height: 12,
              child: totals.turnover == 0
                  ? ColoredBox(
                      color: AppColors.surfaceContainer(context),
                      child: const SizedBox.expand(),
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (_openMetrics.isEmpty) ...[
                          if (totals.income > 0)
                            Expanded(
                              flex: incomeTenths.clamp(1, 1000),
                              child: ColoredBox(color: incomeColor),
                            ),
                          if (totals.expense != 0)
                            Expanded(
                              flex: (1000 - incomeTenths).clamp(1, 1000),
                              child: ColoredBox(color: expenseColor),
                            ),
                        ] else
                          for (final segment in [...incomes, ...expenses])
                            Expanded(
                              flex: (segment.amount / totals.turnover * 1000000)
                                  .round()
                                  .clamp(1, 1000000),
                              child: ColoredBox(color: segment.color),
                            ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 12),
          metric(
            true,
            l10n.analyticsIncome,
            totals.income,
            incomeTenths,
            incomeColor,
            incomes,
          ),
          Divider(height: 1, color: AppColors.outlineVariant(context)),
          metric(
            false,
            l10n.analyticsExpenses,
            totals.expense.abs(),
            1000 - incomeTenths,
            expenseColor,
            expenses,
          ),
        ],
      ),
    );
  }
}
