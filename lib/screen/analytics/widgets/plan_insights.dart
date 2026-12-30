import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/analytics_filter.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/providers/budget_notifier.dart';
import 'package:pecunia/providers/category_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/analytics/analytics_controller.dart';
import 'package:pecunia/screen/analytics/widgets/analytics_category_item.dart';
import 'package:pecunia/screen/home/home_controller.dart';
import 'package:pecunia/screen/transactions/transactions_arguments.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/widgets/fields/pick_date/pick_date_type.dart';
import 'package:pecunia/widgets/setting_transaction/setting_transaction.dart';

final _largest = FutureProvider.autoDispose
    .family<Transaction?, ({int wallet, DateTime start, DateTime end})>((
      ref,
      key,
    ) async {
      ref.watch(transactionNotifierProvider.select((s) => s.revision));
      return ref
          .watch(sqlProviderProvider)
          .transactions
          .selectLargestExpense(
            walletId: key.wallet,
            start: key.start,
            end: key.end,
          );
    });

class PlanInsights extends ConsumerWidget {
  const PlanInsights({super.key, this.expand = false});
  final bool expand;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final state = ref.watch(analyticsNotifierProvider);
    final symbol = ref.watch(
      homeNotifierProvider.select((s) => s.currentWallet?.currency?.symbol),
    );
    final monthly =
        state.period == DateType.month &&
        state.customRange == null &&
        state.filter != AnalyticsFilter.income;
    final limits = ref.watch(budgetNotifierProvider);
    final spent = {
      for (final a in state.category)
        if (a.total < 0) a.category?.id: a.total.abs(),
    };
    final all = ref
        .watch(categoryNotifierProvider)
        .activeCategories(TransactionType.expense);
    final categories = all.where((c) => limits.containsKey(c.id)).toList();
    double ratio(int id) => (spent[id] ?? 0) / (limits[id] ?? 1);
    categories.sort((a, b) => ratio(b.id).compareTo(ratio(a.id)));
    final wallet = ref.watch(
      homeNotifierProvider.select((s) => s.currentWallet?.id),
    );
    final dates = state.interval;
    final prev = state.previousInterval;
    final ends = state.comparisonEnds(DateTime.now());
    dates[1] = ends.current;
    prev[1] = ends.previous;
    final largest = wallet == null || state.filter == AnalyticsFilter.income
        ? null
        : ref
              .watch(
                _largest((wallet: wallet, start: dates.first, end: dates.last)),
              )
              .value;
    final locale = Localizations.localeOf(context).toString();
    final ranges =
        '${formatDateRange(prev.first, prev.last, locale)} → ${formatDateRange(dates.first, dates.last, locale)}';
    final changes = state.changes;
    String money(double n) => n.formatCurrency(symbol);
    String delta(CategoryChange c) {
      final sign = c.diff > 0 ? '+' : '−';
      final pct = c.previous == 0
          ? ' · ${l.uxNew}'
          : ' ($sign${(100 * c.diff.abs() / c.previous).toStringAsFixed(1)}%)';
      return '$sign${money(c.diff.abs())}$pct';
    }

    final expenses = changes
        .where((c) => !c.income)
        .fold<double>(0, (sum, c) => sum + c.diff);
    String label(CategoryChange c) =>
        '${c.category.localizedName(l)} · ${c.income ? l.analyticsIncome : l.analyticsExpenses}';
    return Column(
      children: [
        if (monthly)
          ExpansionTile(
            initiallyExpanded: expand,
            leading: const Icon(Icons.tune_rounded),
            title: Text(l.budgetMonthlyLimit),
            children: [
              if (all.any((c) => !limits.containsKey(c.id)))
                TextButton.icon(
                  icon: const Icon(Icons.add),
                  label: Text(l.shoppingListAddLimitButton),
                  onPressed: () async {
                    final picked = await showModalBottomSheet<int>(
                      context: context,
                      builder: (ctx) => SafeArea(
                        child: ListView(
                          shrinkWrap: true,
                          children: [
                            for (final cat in all)
                              if (!limits.containsKey(cat.id))
                                ListTile(
                                  title: Text(cat.localizedName(l)),
                                  onTap: () => Navigator.pop(ctx, cat.id),
                                ),
                          ],
                        ),
                      ),
                    );
                    if (picked == null || !context.mounted) return;
                    await AnalyticsCategoryItem.showBudgetDialog(
                      context,
                      ref,
                      picked,
                      all.firstWhere((c) => c.id == picked).localizedName(l),
                      null,
                      symbol,
                    );
                  },
                ),
              for (final cat in categories)
                Builder(
                  builder: (context) {
                    final limit = limits[cat.id];
                    final value = spent[cat.id] ?? 0;
                    final name = cat.localizedName(l);
                    return ListTile(
                      title: Text(name),
                      trailing: Icon(
                        limit == null ? Icons.add : Icons.edit_outlined,
                      ),
                      onTap: () => AnalyticsCategoryItem.showBudgetDialog(
                        context,
                        ref,
                        cat.id,
                        name,
                        limit,
                        symbol,
                      ),
                      subtitle: limit == null
                          ? null
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                LinearProgressIndicator(
                                  value: (value / limit).clamp(0, 1),
                                  color: value > limit
                                      ? AppColors.error
                                      : value >= limit * 0.8
                                      ? AppColors.warningDark
                                      : AppColors.income,
                                ),
                                Text(
                                  '${money(value)} / ${money(limit)} · ${value > limit ? l.uxOver : l.planLeft} ${money((limit - value).abs())}',
                                ),
                              ],
                            ),
                    );
                  },
                ),
            ],
          ),
        if (largest != null)
          ListTile(
            leading: const Icon(Icons.receipt_long_outlined),
            title: Text(l.uxLargest),
            subtitle: Text(
              '${largest.description.isEmpty ? largest.category?.localizedName(l) ?? l.analyticsExpenses : largest.description} · ${money(largest.amount.abs())}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () =>
                SettingTransaction.setting(context, largest.type, largest),
          ),
        if (changes.isNotEmpty)
          ExpansionTile(
            title: Text(l.planChange),
            subtitle: Text(
              [
                ranges,
                if (expenses.abs() >= 0.005)
                  '${expenses > 0 ? l.uxRise : l.uxFall} ${money(expenses.abs())}',
                '${l.planLargest} · ${label(changes.first)}',
                delta(changes.first),
              ].join('\n'),
            ),
            children: [
              for (final c in changes)
                ListTile(
                  title: Text(label(c)),
                  leading: Icon(
                    c.diff > 0 ? Icons.trending_up : Icons.trending_down,
                    color: c.income == (c.diff > 0)
                        ? AppColors.income
                        : AppColors.error,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: wallet == null
                      ? null
                      : () {
                          final range = c.current == 0 ? prev : dates;
                          context.push(
                            AppRoute.transactions.path,
                            extra: TransactionsArguments(
                              walletId: wallet,
                              categoryId: c.category.id,
                              startDate: range.first,
                              endDate: range.last,
                              filter: c.income
                                  ? AnalyticsFilter.income
                                  : AnalyticsFilter.expenses,
                            ),
                          );
                        },
                  subtitle: Text(
                    '${money(c.previous)} → ${money(c.current)}\n${delta(c)}',
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
