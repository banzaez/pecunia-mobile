import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/analytics_filter.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/providers/budget_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/util/ext_datetime.dart';

/// Checks if saving [transaction] pushed its category spending to >= 80% or
/// >= 100% of the monthly budget, and shows a floating SnackBar alert if so.
Future<void> checkAndShowBudgetAlert({
  required ScaffoldMessengerState messenger,
  required AppLocalizations l10n,
  required WidgetRef ref,
  required Transaction transaction,
  required Color errorColor,
  required Color warningColor,
  double bottomMargin = 16,
}) async {
  final category = transaction.category;
  if (transaction.amount >= 0 || category == null) return;

  final Map<int, double> budgets;
  try {
    budgets = ref.read(budgetNotifierProvider);
  } catch (_) {
    return;
  }
  final limit = budgets[category.id];
  if (limit == null || limit <= 0) return;

  final now = DateTime.now();
  if (transaction.createdAt.year != now.year ||
      transaction.createdAt.month != now.month) {
    return;
  }

  final walletId = transaction.walletId;
  if (walletId <= 0) return;

  final analytics = await ref
      .read(sqlProviderProvider)
      .analytics
      .selectByWalletId(
        walletId: walletId,
        filter: AnalyticsFilter.expenses,
        detail: false,
        startDate: now.startOfMonth,
        endDate: now.endOfMonth,
      );

  final spent = analytics
      .where((a) => a.category?.id == category.id)
      .fold<double>(0, (sum, a) => sum + a.total.abs());

  final percent = ((spent / limit) * 100).round();
  if (percent < 80) return;

  final catName = category.localizedName(l10n);
  final isExceeded = percent >= 100;
  final message = isExceeded
      ? l10n.budgetExceededAlert(catName, percent)
      : l10n.budgetWarningAlert(catName, percent);

  messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: isExceeded ? errorColor : warningColor,
      behavior: SnackBarBehavior.floating,
      margin: EdgeInsets.fromLTRB(16, 0, 16, bottomMargin),
      duration: const Duration(seconds: 4),
    ),
  );
}
