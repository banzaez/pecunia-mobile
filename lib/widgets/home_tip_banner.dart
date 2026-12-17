import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/backup/backup_controller.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_logger.dart';
import 'package:pecunia/widgets/setting_transaction/setting_transaction.dart';

/// Shows either a first-run quick tips card or a periodic backup reminder
/// banner at the top of the home transaction list.
class HomeTipBanner extends ConsumerStatefulWidget {
  const HomeTipBanner({super.key});

  @override
  ConsumerState<HomeTipBanner> createState() => _HomeTipBannerState();
}

class _HomeTipBannerState extends ConsumerState<HomeTipBanner> {
  static const _tipsDismissedKey = 'home_tips_dismissed_v1';
  static const _backupSnoozedKey = 'backup_reminder_snoozed_v1';

  bool _dismissedTips = true;
  bool _showBackupReminder = false;

  @override
  void initState() {
    super.initState();
    _evaluateVisibility();
  }

  void _evaluateVisibility() {
    try {
      final prefs = ref.read(sharedPreferencesProvider);
      final tipsDismissed = prefs.getBool(_tipsDismissedKey) ?? false;
      final lastBackupMs = prefs.getInt(BackupNotifier.lastBackupKey);
      final snoozedMs = prefs.getInt(_backupSnoozedKey);
      final txCount = ref.read(transactionNotifierProvider).transactions.length;

      final nowMs = DateTime.now().millisecondsSinceEpoch;
      const thirtyDaysMs = 30 * 24 * 60 * 60 * 1000;
      const sevenDaysMs = 7 * 24 * 60 * 60 * 1000;

      final backupOverdue =
          txCount >= 20 &&
          (lastBackupMs == null || (nowMs - lastBackupMs) > thirtyDaysMs) &&
          (snoozedMs == null || (nowMs - snoozedMs) > sevenDaysMs);

      _dismissedTips = tipsDismissed;
      _showBackupReminder = tipsDismissed && backupOverdue;
    } catch (e, st) {
      AppLogger.error('HomeTipBanner._evaluateVisibility', e, st);
      _dismissedTips = true;
      _showBackupReminder = false;
    }
  }

  Future<void> _dismissTips() async {
    setState(() => _dismissedTips = true);
    try {
      await ref
          .read(sharedPreferencesProvider)
          .setBool(_tipsDismissedKey, true);
    } catch (e, st) {
      AppLogger.error('HomeTipBanner.prefs', e, st);
    }
  }

  Future<void> _snoozeBackup() async {
    setState(() => _showBackupReminder = false);
    try {
      await ref
          .read(sharedPreferencesProvider)
          .setInt(_backupSnoozedKey, DateTime.now().millisecondsSinceEpoch);
    } catch (e, st) {
      AppLogger.error('HomeTipBanner.prefs', e, st);
    }
  }

  @override
  Widget build(BuildContext context) {
    final txCount = ref.watch(
      transactionNotifierProvider.select((s) => s.transactions.length),
    );
    final hasCurrency = ref.watch(
      settingsNotifierProvider.select((s) => s.currency != null),
    );
    final hasWallet = ref.watch(
      walletNotifierProvider.select((s) => s.wallets.isNotEmpty),
    );

    if (!_dismissedTips && txCount == 0) {
      final l10n = AppLocalizations.of(context);
      return _OnboardingChecklistCard(
        title: l10n.onboardingTitle,
        steps: [
          _ChecklistStep(
            label: l10n.onboardingStepCurrency,
            done: hasCurrency,
            onTap: () => context.go(AppRoute.profile.path),
          ),
          _ChecklistStep(
            label: l10n.onboardingStepWallet,
            done: hasWallet,
            onTap: () => context.push(AppRoute.wallets.path),
          ),
          _ChecklistStep(
            label: l10n.onboardingStepTransaction,
            done: false,
            onTap: () =>
                SettingTransaction.setting(context, TransactionType.expense),
          ),
        ],
        onDismiss: _dismissTips,
      );
    }

    if (!_dismissedTips) {
      final l10n = AppLocalizations.of(context);
      return _BannerCard(
        icon: Icons.lightbulb_outline_rounded,
        accent: AppColors.brandAccent(context),
        title: l10n.homeTipsTitle,
        body: l10n.homeTipsBody,
        onDismiss: _dismissTips,
      );
    }

    if (_showBackupReminder) {
      final l10n = AppLocalizations.of(context);
      return _BannerCard(
        icon: Icons.cloud_upload_outlined,
        accent: AppColors.accentOnSurface(context),
        title: l10n.backupReminderTitle,
        body: l10n.backupReminderBody,
        actionLabel: l10n.backupTitle,
        onAction: () => context.push(AppRoute.backup.path),
        onDismiss: _snoozeBackup,
      );
    }

    return const SizedBox.shrink();
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({
    required this.icon,
    required this.accent,
    required this.title,
    required this.body,
    required this.onDismiss,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String body;
  final VoidCallback onDismiss;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow(context),
        borderRadius: AppRadius.lgAll,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, size: 20, color: accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyle.titleMd(
                    color: AppColors.onSurface(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: AppTextStyle.bodySm(
                    color: AppColors.onSurfaceVariant(context),
                  ),
                ),
                if (actionLabel != null && onAction != null) ...[
                  const SizedBox(height: 6),
                  GestureDetector(
                    onTap: onAction,
                    child: Text(
                      actionLabel!,
                      style: AppTextStyle.labelMd(color: accent),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: onDismiss,
            borderRadius: AppRadius.fullAll,
            child: SizedBox(
              width: 24,
              height: 24,
              child: Icon(
                Icons.close_rounded,
                size: 16,
                color: AppColors.onSurfaceVariant(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChecklistStep {
  const _ChecklistStep({
    required this.label,
    required this.done,
    required this.onTap,
  });

  final String label;
  final bool done;
  final VoidCallback onTap;
}

class _OnboardingChecklistCard extends StatelessWidget {
  const _OnboardingChecklistCard({
    required this.title,
    required this.steps,
    required this.onDismiss,
  });

  final String title;
  final List<_ChecklistStep> steps;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary(context);
    final onSurface = AppColors.onSurface(context);
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow(context),
        borderRadius: AppRadius.lgAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.rocket_launch_outlined, size: 18, color: primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyle.titleMd(color: onSurface),
                ),
              ),
              InkWell(
                onTap: onDismiss,
                borderRadius: AppRadius.fullAll,
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: Icon(
                    Icons.close_rounded,
                    size: 16,
                    color: onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final step in steps)
            InkWell(
              onTap: step.onTap,
              borderRadius: AppRadius.baseAll,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                child: Row(
                  children: [
                    Icon(
                      step.done
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 18,
                      color: step.done
                          ? AppColors.incomeOnSurface(context)
                          : primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        step.label,
                        style:
                            AppTextStyle.bodyMd(
                              color: step.done ? onSurfaceVariant : onSurface,
                            ).copyWith(
                              decoration: step.done
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: onSurfaceVariant,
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
