import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/providers/app_lock_notifier.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_constants.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/widgets/app_bottom_sheet.dart';
import 'package:pecunia/widgets/custom_app_bar.dart';
import 'package:pecunia/widgets/fields/app_switch.dart';
import 'package:pecunia/widgets/fields/currency_field.dart';
import 'package:pecunia/widgets/floating_bottom_nav.dart';
import 'package:pecunia/widgets/list_edge_fade.dart';
import 'package:pecunia/widgets/settings_section.dart';
import 'package:pecunia/widgets/switch_language.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsNotifierProvider);
    final systemBottom = MediaQuery.paddingOf(context).bottom;
    final appLock = ref.watch(appLockNotifierProvider);
    final appLockEnabled = appLock.enabled;
    final primary = AppColors.primary(context);
    final secondary = AppColors.secondary(context);
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);

    return Scaffold(
      appBar: CustomAppBar(title: l10n.profileTitle, showBackButton: false),
      body: Stack(
        children: [
          Positioned.fill(
            child: ListView(
              padding: EdgeInsets.fromLTRB(16, 12, 16, systemBottom + 116),
              children: [
                _sectionHeader(context, l10n.profileAppearance),
                const SizedBox(height: 8),
                _settingsCard(
                  context,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Theme Selector
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.palette_outlined,
                                  size: 20,
                                  color: primary,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    l10n.profileTheme,
                                    style: AppTextStyle.titleMd(
                                      color: AppColors.onSurface(context),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            AppSwitch<ThemeMode>(
                              onChange: (value) => ref
                                  .read(settingsNotifierProvider.notifier)
                                  .setThemeMode(value),
                              values: [
                                AppSwitchValue(
                                  label: l10n.light,
                                  value: ThemeMode.light,
                                ),
                                AppSwitchValue(
                                  label: l10n.dark,
                                  value: ThemeMode.dark,
                                ),
                                AppSwitchValue(
                                  label: l10n.themeSystem,
                                  value: ThemeMode.system,
                                ),
                              ],
                              value: settings.themeMode,
                            ),
                          ],
                        ),
                      ),
                      _divider(context),
                      // Primary Currency
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.currency_exchange_rounded,
                                  size: 20,
                                  color: primary,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    l10n.profileMainCurrency,
                                    style: AppTextStyle.titleMd(
                                      color: AppColors.onSurface(context),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            CurrencyField(
                              semanticLabel: l10n.profileMainCurrency,
                              onChange: (value) => ref
                                  .read(settingsNotifierProvider.notifier)
                                  .setCurrency(value),
                              currency: settings.currency,
                            ),
                          ],
                        ),
                      ),
                      _divider(context),
                      _navTile(
                        context,
                        icon: Icons.tune_rounded,
                        iconColor: primary,
                        title: l10n.currencyRatesTitle,
                        onTap: () => context.push(AppRoute.currencyRates.path),
                      ),
                      _divider(context),
                      // Language
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.language_rounded,
                              size: 20,
                              color: primary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                l10n.profileLanguage,
                                style: AppTextStyle.titleMd(
                                  color: AppColors.onSurface(context),
                                ),
                              ),
                            ),
                            const SwitchLanguage(),
                          ],
                        ),
                      ),
                      _divider(context),
                      // App Lock Toggle
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.lock_outline_rounded,
                              size: 20,
                              color: primary,
                            ),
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
                              value: appLockEnabled,
                              activeTrackColor: primary,
                              onChanged: (enabled) => _onAppLockChanged(
                                context,
                                ref,
                                l10n,
                                enabled,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (appLockEnabled) ...[
                        _divider(context),
                        ColoredBox(
                          color: AppColors.surfaceContainerLow(
                            context,
                          ).withValues(alpha: 0.5),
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
                                            .read(
                                              appLockNotifierProvider.notifier,
                                            )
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
                                _divider(context),
                              ],
                              _navTile(
                                context,
                                icon: Icons.pin_outlined,
                                iconColor: onSurfaceVariant,
                                title: l10n.appLockChangePin,
                                onTap: () => _onChangePin(context, ref, l10n),
                              ),
                              _divider(context),
                              _navTile(
                                context,
                                icon: Icons.timer_outlined,
                                iconColor: onSurfaceVariant,
                                title: l10n.appLockDelay,
                                subtitle: _formatLockDelay(
                                  l10n,
                                  appLock.lockDelaySeconds,
                                ),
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
                  ),
                ),
                const SizedBox(height: 20),
                _sectionHeader(context, l10n.profileManagement),
                const SizedBox(height: 8),
                _settingsCard(
                  context,
                  child: Column(
                    children: [
                      _navTile(
                        context,
                        icon: Icons.account_balance_wallet_outlined,
                        iconColor: primary,
                        title: l10n.walletsButton,
                        onTap: () => context.push(AppRoute.wallets.path),
                      ),
                      _divider(context),
                      _navTile(
                        context,
                        icon: Icons.category_outlined,
                        iconColor: primary,
                        title: l10n.categoriesButton,
                        onTap: () => context.push(AppRoute.categories.path),
                      ),
                      _divider(context),
                      _navTile(
                        context,
                        icon: Icons.repeat_rounded,
                        iconColor: primary,
                        title: l10n.recurringTitle,
                        onTap: () => context.push(AppRoute.recurring.path),
                      ),
                      _divider(context),
                      _navTile(
                        context,
                        icon: Icons.backup_outlined,
                        iconColor: primary,
                        title: l10n.backupButton,
                        onTap: () => context.push(AppRoute.backup.path),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _sectionHeader(context, l10n.profileAbout),
                const SizedBox(height: 8),
                _settingsCard(
                  context,
                  child: Column(
                    children: [
                      _navTile(
                        context,
                        icon: Icons.favorite_rounded,
                        iconColor: AppColors.expenseAccent(context),
                        title: l10n.profileDonate,
                        onTap: () => context.push(AppRoute.donate.path),
                      ),
                      _divider(context),
                      _navTile(
                        context,
                        icon: Icons.mail_outline_rounded,
                        iconColor: onSurfaceVariant,
                        title: l10n.profileSupport,
                        subtitle: AppConstants.supportEmail,
                        trailingIcon: Icons.open_in_new_rounded,
                        onTap: () => _launchUrl(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: FutureBuilder<PackageInfo>(
                    future: PackageInfo.fromPlatform(),
                    builder: (context, snapshot) {
                      final version =
                          snapshot.data?.version ?? AppConstants.appVersion;
                      return Text(
                        '${AppConstants.appName} · $version',
                        style: AppTextStyle.bodySm(
                          color: onSurfaceVariant,
                        ).copyWith(fontFeatures: AppTextStyle.tabularFigures),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 110,
            child: ListEdgeFade(height: 110, forBottomNav: true),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FloatingBottomNav(activeTab: FloatingNavTab.profile),
          ),
        ],
      ),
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
    appBottomSheet(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              l10n.appLockDelay,
              style: AppTextStyle.titleLg(
                color: AppColors.onSurface(context),
              ),
            ),
          ),
          for (final seconds in AppLockNotifier.availableLockDelays)
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              title: Text(
                _formatLockDelay(l10n, seconds),
                style: AppTextStyle.bodyLg(
                  color: AppColors.onSurface(context),
                ),
              ),
              trailing: seconds == currentSeconds
                  ? Icon(
                      Icons.check_rounded,
                      color: AppColors.primary(context),
                    )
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
      builder: (_) => _VerifyPinDialog(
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
      builder: (_) => _SetPinDialog(
        title: l10n.appLockSetPinTitle,
        l10n: l10n,
      ),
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
      builder: (_) => _SetPinDialog(
        title: l10n.appLockChangePinTitle,
        l10n: l10n,
      ),
    );
    if (pin == null || !AppLockNotifier.pinPattern.hasMatch(pin)) return;
    if (!context.mounted) return;
    await ref.read(appLockNotifierProvider.notifier).changePin(pin);
  }

  Widget _sectionHeader(BuildContext context, String title) =>
      SettingsSectionHeader(title: title);

  Widget _settingsCard(BuildContext context, {required Widget child}) =>
      SettingsCard(child: child);

  Widget _divider(BuildContext context) => const SettingsDivider();

  Widget _navTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    IconData trailingIcon = Icons.chevron_right_rounded,
    required VoidCallback onTap,
  }) => SettingsNavTile(
    icon: icon,
    iconColor: iconColor,
    title: title,
    subtitle: subtitle,
    trailingIcon: trailingIcon,
    onTap: onTap,
  );

  Future<void> _launchUrl(BuildContext context) async {
    final Uri url = Uri.parse('mailto:${AppConstants.supportEmail}');
    if (!await launchUrl(url) && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).error)),
      );
    }
  }
}

class _SetPinDialog extends StatefulWidget {
  const _SetPinDialog({required this.title, required this.l10n});

  final String title;
  final AppLocalizations l10n;

  @override
  State<_SetPinDialog> createState() => _SetPinDialogState();
}

class _SetPinDialogState extends State<_SetPinDialog> {
  final _pinController = TextEditingController();
  final _confirmController = TextEditingController();
  var _canSave = false;
  var _mismatch = false;

  @override
  void dispose() {
    _pinController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _onChanged() {
    final pin = _pinController.text.trim();
    final confirm = _confirmController.text.trim();
    final validPin = AppLockNotifier.pinPattern.hasMatch(pin);
    final mismatch = confirm.isNotEmpty && pin != confirm;
    final canSave = validPin && pin == confirm;
    if (canSave != _canSave || mismatch != _mismatch) {
      setState(() {
        _canSave = canSave;
        _mismatch = mismatch;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.appLockSetPinContent),
          AppSpaces.v16,
          TextField(
            controller: _pinController,
            obscureText: true,
            autocorrect: false,
            enableSuggestions: false,
            autofocus: true,
            maxLength: 12,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.appLockPinLabel,
              counterText: '',
              floatingLabelAlignment: FloatingLabelAlignment.center,
            ),
            onChanged: (_) => _onChanged(),
          ),
          AppSpaces.v12,
          TextField(
            controller: _confirmController,
            obscureText: true,
            autocorrect: false,
            enableSuggestions: false,
            maxLength: 12,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: l10n.backupPasswordConfirmLabel,
              counterText: '',
              errorText: _mismatch ? l10n.backupPasswordMismatchError : null,
              floatingLabelAlignment: FloatingLabelAlignment.center,
            ),
            onChanged: (_) => _onChanged(),
            onSubmitted: (_) {
              if (_canSave) {
                Navigator.of(context).pop(_pinController.text.trim());
              }
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.dialogDeleteCancel),
        ),
        TextButton(
          onPressed: _canSave
              ? () => Navigator.of(context).pop(_pinController.text.trim())
              : null,
          child: Text(l10n.appLockSavePin),
        ),
      ],
    );
  }
}

class _VerifyPinDialog extends StatefulWidget {
  const _VerifyPinDialog({
    required this.title,
    required this.l10n,
    required this.verify,
  });

  final String title;
  final AppLocalizations l10n;
  final Future<bool> Function(String pin) verify;

  @override
  State<_VerifyPinDialog> createState() => _VerifyPinDialogState();
}

class _VerifyPinDialogState extends State<_VerifyPinDialog> {
  final _pinController = TextEditingController();
  var _checking = false;
  String? _error;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final pin = _pinController.text.trim();
    if (_checking || pin.isEmpty) return;
    setState(() {
      _checking = true;
      _error = null;
    });
    final ok = await widget.verify(pin);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _checking = false;
        _error = widget.l10n.appLockPinError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _pinController,
        obscureText: true,
        autocorrect: false,
        enableSuggestions: false,
        autofocus: true,
        maxLength: 12,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          labelText: l10n.appLockPinLabel,
          counterText: '',
          errorText: _error,
          floatingLabelAlignment: FloatingLabelAlignment.center,
        ),
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: _checking ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.dialogDeleteCancel),
        ),
        TextButton(
          onPressed: _checking ? null : _submit,
          child: Text(l10n.appLockUnlock),
        ),
      ],
    );
  }
}
