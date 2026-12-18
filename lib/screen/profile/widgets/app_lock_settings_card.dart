import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/providers/app_lock_notifier.dart';
import 'package:pecunia/screen/profile/widgets/set_pin_dialog.dart';
import 'package:pecunia/screen/profile/widgets/verify_pin_dialog.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/widgets/app_bottom_sheet.dart';
import 'package:pecunia/widgets/settings_section.dart';

/// App lock toggle plus biometrics / PIN / auto-lock delay options.
/// Embeds into a surrounding settings card (no card chrome of its own).
class AppLockSettingsCard extends ConsumerWidget {
  const AppLockSettingsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final appLock = ref.watch(appLockNotifierProvider);
    final primary = AppColors.primary(context);
    final secondary = AppColors.secondary(context);
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Icon(Icons.lock_outline_rounded, size: 20, color: primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.appLockEnable,
                  style: AppTextStyle.titleMd(
                    color: AppColors.onSurface(context),
                  ),
                ),
              ),
              Switch.adaptive(
                value: appLock.enabled,
                activeTrackColor: primary,
                onChanged: (enabled) =>
                    _onAppLockChanged(context, ref, l10n, enabled),
              ),
            ],
          ),
        ),
        if (appLock.enabled) ...[
          const SettingsDivider(),
          ColoredBox(
            color: AppColors.surfaceContainerLow(context)
                .withValues(alpha: 0.5),
            child: Column(
              children: [
                if (appLock.biometricAvailable) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.fingerprint_rounded,
                          size: 20,
                          color: secondary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            l10n.appLockBiometricEnable,
                            style: AppTextStyle.titleMd(
                              color: AppColors.onSurface(context),
                            ),
                          ),
                        ),
                        Switch.adaptive(
                          value: appLock.biometricEnabled,
                          activeTrackColor: secondary,
                          onChanged: (value) => ref
                              .read(appLockNotifierProvider.notifier)
                              .setBiometricEnabled(
                                value,
                                verifyReason: value
                                    ? l10n.appLockBiometricReason
                                    : null,
                              ),
                        ),
                      ],
                    ),
                  ),
                  const SettingsDivider(),
                ],
                SettingsNavTile(
                  icon: Icons.pin_outlined,
                  iconColor: onSurfaceVariant,
                  title: l10n.appLockChangePin,
                  onTap: () => _onChangePin(context, ref, l10n),
                ),
                const SettingsDivider(),
                SettingsNavTile(
                  icon: Icons.timer_outlined,
                  iconColor: onSurfaceVariant,
                  title: l10n.appLockDelay,
                  subtitle: _formatLockDelay(l10n, appLock.lockDelaySeconds),
                  onTap: () => _onPickLockDelay(
                    context,
                    ref,
                    l10n,
                    appLock.lockDelaySeconds,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  String _formatLockDelay(AppLocalizations l10n, int seconds) {
    if (seconds <= 0) return l10n.appLockDelayImmediate;
    if (seconds < 60) return l10n.appLockDelaySeconds(seconds);
    return l10n.appLockDelayMinutes(seconds ~/ 60);
  }

  void _onPickLockDelay(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    int currentSeconds,
  ) {
    appBottomSheet<void>(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              l10n.appLockDelay,
              style: AppTextStyle.titleLg(color: AppColors.onSurface(context)),
            ),
          ),
          for (final seconds in AppLockNotifier.availableLockDelays)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              title: Text(
                _formatLockDelay(l10n, seconds),
                style: AppTextStyle.bodyLg(color: AppColors.onSurface(context)),
              ),
              trailing: seconds == currentSeconds
                  ? Icon(Icons.check_rounded, color: AppColors.primary(context))
                  : null,
              onTap: () {
                ref
                    .read(appLockNotifierProvider.notifier)
                    .setLockDelaySeconds(seconds);
                Navigator.of(context).pop();
              },
            ),
        ],
      ),
    );
  }

  Future<bool> _verifyAccess(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final lock = ref.read(appLockNotifierProvider);
    final notifier = ref.read(appLockNotifierProvider.notifier);
    if (lock.canUseBiometrics) {
      final ok = await notifier.verifyBiometrics(
        reason: l10n.appLockBiometricReason,
      );
      if (ok) return true;
      if (!context.mounted) return false;
    }
    final verified = await showDialog<bool>(
      context: context,
      builder: (_) => VerifyPinDialog(
        title: l10n.appLockTitle,
        l10n: l10n,
        verify: notifier.verifyCurrentPin,
      ),
    );
    return verified == true;
  }

  Future<void> _onAppLockChanged(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    bool enabled,
  ) async {
    if (!enabled) {
      final verified = await _verifyAccess(context, ref, l10n);
      if (!verified || !context.mounted) return;
      await ref.read(appLockNotifierProvider.notifier).setEnabled(false);
      return;
    }

    final pin = await showDialog<String>(
      context: context,
      builder: (_) => SetPinDialog(title: l10n.appLockSetPinTitle, l10n: l10n),
    );
    if (pin == null || !AppLockNotifier.pinPattern.hasMatch(pin)) return;
    if (!context.mounted) return;
    await ref.read(appLockNotifierProvider.notifier).setEnabled(true, pin: pin);
  }

  Future<void> _onChangePin(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
  ) async {
    final verified = await _verifyAccess(context, ref, l10n);
    if (!verified || !context.mounted) return;

    final pin = await showDialog<String>(
      context: context,
      builder: (_) =>
          SetPinDialog(title: l10n.appLockChangePinTitle, l10n: l10n),
    );
    if (pin == null || !AppLockNotifier.pinPattern.hasMatch(pin)) return;
    if (!context.mounted) return;
    await ref.read(appLockNotifierProvider.notifier).changePin(pin);
  }
}
