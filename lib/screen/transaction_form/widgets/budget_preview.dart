import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/analytics_filter.dart';
import 'package:pecunia/providers/budget_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/widgets/fields/number_field.dart';

final _spending = FutureProvider.autoDispose
    .family<Map<int?, double>, ({int wallet, DateTime month})>((
      ref,
      key,
    ) async {
      ref.watch(transactionNotifierProvider.select((s) => s.revision));
      final rows = await ref
          .watch(sqlProviderProvider)
          .analytics
          .selectByWalletId(
            walletId: key.wallet,
            filter: AnalyticsFilter.expenses,
            startDate: key.month,
            endDate: key.month.endOfMonth,
          );
      return {for (final row in rows) row.category?.id: row.total.abs()};
    });

class BudgetPreview extends ConsumerWidget {
  const BudgetPreview({
    super.key,
    required this.wallet,
    required this.category,
    required this.date,
    required this.amount,
    required this.symbol,
  });
  final int wallet;
  final int category;
  final DateTime date;
  final NumberEditingController amount;
  final String? symbol;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final limit = ref.watch(
      budgetNotifierProvider.select((limits) => limits[category]),
    );
    if (limit == null) return const SizedBox.shrink();
    final spent = ref
        .watch(_spending((wallet: wallet, month: date.startOfMonth)))
        .value;
    if (spent == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: amount,
      builder: (context, _) {
        final left =
            ((limit - (spent[category] ?? 0) - (amount.completeAmount ?? 0)) *
                    100)
                .round() /
            100;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LinearProgressIndicator(
                value: (1 - left / limit).clamp(0, 1),
                color: left < 0 ? AppColors.error : null,
              ),
              Text(
                '${l.uxAfter} · ${left < 0 ? l.uxOver : l.planLeft} ${left.abs().formatCurrency(symbol)} / ${limit.formatCurrency(symbol)}',
                textAlign: TextAlign.center,
                style: TextStyle(color: left < 0 ? AppColors.error : null),
              ),
            ],
          ),
        );
      },
    );
  }
}
