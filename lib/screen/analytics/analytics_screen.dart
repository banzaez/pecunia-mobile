import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/analytics_filter.dart';
import 'package:pecunia/models/currency.dart';
import 'package:pecunia/providers/currency_rate_notifier.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/screen/analytics/analytics_controller.dart';
import 'package:pecunia/screen/analytics/widgets/analytics_bottom_overlay.dart';
import 'package:pecunia/screen/analytics/widgets/analytics_category_list.dart';
import 'package:pecunia/screen/analytics/widgets/analytics_top_overlay.dart';
import 'package:pecunia/screen/home/home_controller.dart';
import 'package:pecunia/screen/home/widgets/home_header_button.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/widgets/fields/pick_date/pick_date_type.dart';
import 'package:pecunia/widgets/provider_error_listener.dart';

Future<void> pickAnalyticsDate(BuildContext context, WidgetRef ref) async {
  final state = ref.read(analyticsNotifierProvider);
  final now = DateTime.now();
  final firstDate = DateTime(2000);
  final lastDate = DateTime(now.year + 5, 12, 31);
  final rawRange = state.customRange ??
      DateTimeRange(start: state.interval.first, end: state.interval.last);
  var start = DateTime(rawRange.start.year, rawRange.start.month, rawRange.start.day);
  var end = DateTime(rawRange.end.year, rawRange.end.month, rawRange.end.day);
  if (start.isBefore(firstDate)) start = firstDate;
  if (start.isAfter(lastDate)) start = lastDate;
  if (end.isAfter(lastDate)) end = lastDate;
  if (end.isBefore(start)) end = start;
  final initialRange = DateTimeRange(start: start, end: end);
  final picked = await showDateRangePicker(
    context: context,
    initialDateRange: initialRange,
    firstDate: firstDate,
    lastDate: lastDate,
  );
  if (picked != null && context.mounted) {
    final notifier = ref.read(analyticsNotifierProvider.notifier);
    if (picked.start.year == picked.end.year &&
        picked.start.month == picked.end.month &&
        picked.start.day == picked.end.day) {
      notifier.setDate(picked.start, DateType.day);
    } else {
      notifier.setCustomRange(picked);
    }
  }
}

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final walletName = ref.watch(
      homeNotifierProvider.select((s) => s.currentWallet?.name),
    );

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
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: HomeHeaderButton(
              icon: Icons.arrow_back_rounded,
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: () => context.pop(),
            ),
          ),
        ),
        title: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.analyticsTitle,
              style: AppTextStyle.titleLg(
                color: AppColors.onSurface(context),
              ),
            ),
            if (walletName != null && walletName.isNotEmpty)
              Text(
                walletName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle.bodySm(
                  color: AppColors.onSurfaceVariant(context),
                ),
              ),
          ],
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: HomeHeaderButton(
                icon: Icons.date_range_rounded,
                tooltip: l10n.periodCustom,
                onPressed: () => pickAnalyticsDate(context, ref),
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
    final isLoading = ref.watch(
      analyticsNotifierProvider.select((s) => s.isLoading),
    );

    const graphHeight = 216.0;

    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: FocusTraversalOrder(
                    order: const NumericFocusOrder(1),
                    child: CustomScrollView(
                      clipBehavior: Clip.none,
                      slivers: [
                        const SliverToBoxAdapter(
                          child: SizedBox(height: 8),
                        ),
                        const SliverToBoxAdapter(
                          child: _AnalyticsInsightsBar(),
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
                if (isLoading)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: LinearProgressIndicator(
                      minHeight: 2,
                      backgroundColor: Colors.transparent,
                      color: AppColors.brandAccent(context),
                    ),
                  ),
              ],
            ),
          ),
          const FocusTraversalOrder(
            order: NumericFocusOrder(2),
            child: AnalyticsBottomOverlay(),
          ),
        ],
      ),
    );
  }
}

class _AnalyticsInsightsBar extends ConsumerWidget {
  const _AnalyticsInsightsBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(analyticsNotifierProvider);
    final settings = ref.watch(settingsNotifierProvider);
    final isRoundUp = settings.isRoundUp;
    final mainCurrency = settings.currency;
    ref.watch(currencyRateNotifierProvider);
    final delta = state.deltaPercent;
    final allTotals = state.allWalletsTotals;
    final customRange = state.customRange;

    if (delta == null && allTotals.isEmpty && customRange == null) {
      return const SizedBox.shrink();
    }

    final isExpenses = state.filter == AnalyticsFilter.expenses;
    final isGood = delta == null
        ? true
        : isExpenses
            ? delta <= 0
            : delta >= 0;
    final sign = (delta ?? 0) >= 0 ? '+' : '−';
    final deltaText = delta != null
        ? '$sign${delta.abs().toStringAsFixed(1)}%'
        : null;

    const currencyService = CurrencyService();
    final totalsSummary = allTotals.entries
        .map((e) {
          final formatted = e.value.formatSumCustom(roundUp: isRoundUp);
          final sym = currencyService.findByCode(e.key)?.symbol ?? e.key;
          return sym.isEmpty ? formatted : '$formatted $sym';
        })
        .join(' · ');

    String? netWorthSuffix;
    if (allTotals.length > 1 && mainCurrency != null) {
      final rateNotifier = ref.read(currencyRateNotifierProvider.notifier);
      if (!rateNotifier.hasMissingRates(allTotals, mainCurrency.code)) {
        final converted = rateNotifier.convertTotal(
          allTotals,
          mainCurrency.code,
        );
        final formattedNetWorth = converted.formatSumCustom(roundUp: isRoundUp);
        netWorthSuffix = ' (≈ $formattedNetWorth ${mainCurrency.symbol})';
      }
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          if (deltaText != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isGood
                    ? AppColors.incomeContainerColor(context)
                    : AppColors.expenseContainerColor(context),
                borderRadius: BorderRadius.circular(9999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    (delta ?? 0) >= 0
                        ? Icons.trending_up_rounded
                        : Icons.trending_down_rounded,
                    size: 14,
                    color: isGood
                        ? AppColors.onIncomeContainerColor(context)
                        : AppColors.onExpenseContainerColor(context),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    l10n.analyticsVsPrevious(deltaText),
                    style: AppTextStyle.labelMd(
                      color: isGood
                          ? AppColors.onIncomeContainerColor(context)
                          : AppColors.onExpenseContainerColor(context),
                    ).copyWith(fontFeatures: AppTextStyle.tabularFigures),
                  ),
                ],
              ),
            ),
          if (totalsSummary.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow(context),
                borderRadius: BorderRadius.circular(9999),
                border: Border.all(color: AppColors.outlineVariant(context)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 14,
                    color: AppColors.primary(context),
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      '${l10n.analyticsAllWallets}: $totalsSummary${netWorthSuffix ?? ''}',
                      style: AppTextStyle.labelMd(
                        color: AppColors.onSurface(context),
                      ).copyWith(
                        fontFamily: AppTextStyle.ibmPlexMono,
                        fontFeatures: AppTextStyle.tabularFigures,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          if (customRange != null)
            InkWell(
              onTap: () => ref
                  .read(analyticsNotifierProvider.notifier)
                  .clearCustomRange(),
              borderRadius: BorderRadius.circular(9999),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer(context),
                  borderRadius: BorderRadius.circular(9999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${customRange.start.formatDDMMM} – ${customRange.end.formatDDMMM}',
                      style: AppTextStyle.labelMd(
                        color: AppColors.onPrimaryContainer(context),
                      ).copyWith(fontFeatures: AppTextStyle.tabularFigures),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.close_rounded,
                      size: 14,
                      color: AppColors.onPrimaryContainer(context),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
