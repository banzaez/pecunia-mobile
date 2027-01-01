import 'package:pecunia/screen/recurring/missed_runs.dart';
import 'package:pecunia/util/app_snackbars.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/recurring_rule.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/category_notifier.dart';
import 'package:pecunia/providers/recurring_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/category_icon_helper.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/widgets/custom_app_bar.dart';
import 'package:pecunia/widgets/dialogs/confirm_delete_dialog.dart';
import 'package:pecunia/widgets/empty_state_view.dart';

class RecurringScreen extends ConsumerWidget {
  const RecurringScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final rules = ref.watch(recurringNotifierProvider);
    final wallets = ref.watch(walletNotifierProvider).wallets;
    final walletMap = {for (final w in wallets) w.id: w};
    final systemBottom = MediaQuery.paddingOf(context).bottom;
    final primary = AppColors.primary(context);

    return Scaffold(
      appBar: CustomAppBar(
        title: l10n.recurringTitle,
        actions: [
          IconButton(
            tooltip: l10n.recurringAdd,
            onPressed: wallets.isEmpty
                ? null
                : () => context.push(AppRoute.recurringForm.path),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: rules.isEmpty
          ? EmptyStateView(
              icon: Icons.repeat_rounded,
              title: l10n.recurringEmptyTitle,
              subtitle: l10n.recurringEmptySubtitle,
              accentColor: primary,
            )
          : ListView.separated(
              padding: EdgeInsets.fromLTRB(16, 12, 16, systemBottom + 24),
              itemCount: rules.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final rule = rules[index];
                final wallet = walletMap[rule.walletId];
                return _RecurringRuleCard(
                  rule: rule,
                  wallet: wallet,
                  onTogglePause: () async {
                    final notifier = ref.read(
                      recurringNotifierProvider.notifier,
                    );
                    try {
                      if (!rule.isPaused) {
                        await notifier.togglePause(rule.id);
                        return;
                      }
                      final next = await confirmMissedRuns(
                        context,
                        rule.copyWith(isPaused: false),
                        wallet?.currency?.symbol,
                      );
                      if (next == null || !context.mounted) return;
                      await notifier.updateRule(next);
                      await notifier.processDueRules();
                    } catch (_) {
                      if (context.mounted) {
                        showAppSnackBar(context, l10n.uxFail);
                      }
                    }
                  },
                  onEdit: () =>
                      context.push(AppRoute.recurringForm.path, extra: rule),
                  onDelete: () async {
                    final confirmed = await showConfirmDeleteDialog(context);
                    if (confirmed && context.mounted) {
                      final notifier = ref.read(
                        recurringNotifierProvider.notifier,
                      );
                      final notice = prepareUndoNotice(
                        context,
                        '${l10n.undoDeleted} · ${rule.description.isEmpty ? l10n.recurringTitle : rule.description}',
                      );
                      await notifier.removeRule(rule.id);
                      notice(() => notifier.addRule(rule));
                    }
                  },
                );
              },
            ),
    );
  }
}

class _RecurringRuleCard extends ConsumerWidget {
  const _RecurringRuleCard({
    required this.rule,
    required this.wallet,
    required this.onTogglePause,
    required this.onEdit,
    required this.onDelete,
  });

  final RecurringRule rule;
  final Wallet? wallet;
  final VoidCallback onTogglePause;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final categoryState = ref.watch(categoryNotifierProvider);
    final category = categoryState.findById(rule.categoryId);
    final subcategory = rule.subcategoryId != null
        ? categoryState.findById(rule.subcategoryId!)
        : null;
    final isIncome = rule.amount >= 0;
    final accent = isIncome
        ? AppColors.incomeOnSurface(context)
        : AppColors.expenseAccent(context);
    final onSurface = AppColors.onSurface(context);
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);
    final outlineVariant = AppColors.outlineVariant(context);

    final categoryLabel = (category ?? FinanceCategories.otherExpenses)
        .localizedName(l10n);
    final fullCategoryLabel = subcategory != null
        ? '$categoryLabel · ${subcategory.localizedName(l10n)}'
        : categoryLabel;
    final freqLabel = rule.frequency == RecurringFrequency.weekly
        ? l10n.tranRepeatWeekly
        : l10n.tranRepeatMonthly;
    final currencySymbol = wallet?.currency?.symbol ?? '';
    final sign = isIncome ? '+' : '-';
    final amountText = '$sign${rule.amount.abs().formatSum}$currencySymbol';

    return Opacity(
      opacity: rule.isPaused ? 0.65 : 1.0,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest(context),
          borderRadius: AppRadius.lgAll,
          border: Border.all(color: outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: isIncome
                        ? AppColors.incomeContainerColor(context)
                        : AppColors.expenseContainerColor(context),
                    borderRadius: AppRadius.mdAll,
                  ),
                  child: Icon(
                    CategoryIconHelper.getCategoryIcon(category),
                    color: isIncome
                        ? AppColors.onIncomeContainerColor(context)
                        : AppColors.onExpenseContainerColor(context),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fullCategoryLabel,
                        style: AppTextStyle.titleMd(color: onSurface),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (rule.description.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          rule.description,
                          style: AppTextStyle.bodySm(color: onSurfaceVariant),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  amountText,
                  style: AppTextStyle.monoTitleMd(color: accent),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (wallet != null)
                  _InfoChip(
                    icon: Icons.account_balance_wallet_outlined,
                    label: wallet!.name,
                  ),
                _InfoChip(icon: Icons.repeat_rounded, label: freqLabel),
                _InfoChip(
                  icon: Icons.event_outlined,
                  label: l10n.recurringNextRun(
                    rule.nextRunDate.toFormat('dd MMM yyyy'),
                  ),
                ),
                if (rule.isPaused)
                  _InfoChip(
                    icon: Icons.pause_circle_outline_rounded,
                    label: l10n.recurringPaused,
                    highlight: true,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Divider(height: 1, color: outlineVariant),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: onTogglePause,
                  icon: Icon(
                    rule.isPaused
                        ? Icons.play_arrow_rounded
                        : Icons.pause_rounded,
                    size: 18,
                  ),
                  label: Text(
                    rule.isPaused ? l10n.recurringResume : l10n.recurringPause,
                  ),
                ),
                IconButton(
                  tooltip: l10n.recurringEdit,
                  onPressed: onEdit,
                  icon: Icon(
                    Icons.edit_outlined,
                    size: 20,
                    color: onSurfaceVariant,
                  ),
                ),
                IconButton(
                  tooltip: l10n.dialogDeleteDelete,
                  onPressed: onDelete,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 20,
                    color: AppColors.errorOnSurface(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({
    required this.icon,
    required this.label,
    this.highlight = false,
  });

  final IconData icon;
  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final bg = highlight
        ? AppColors.expenseContainerColor(context)
        : AppColors.surfaceContainerLow(context);
    final fg = highlight
        ? AppColors.onExpenseContainerColor(context)
        : AppColors.onSurfaceVariant(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: AppRadius.fullAll),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 4),
          Text(label, style: AppTextStyle.bodySm(color: fg)),
        ],
      ),
    );
  }
}
