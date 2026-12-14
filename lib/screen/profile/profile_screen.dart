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
import 'package:pecunia/widgets/custom_app_bar.dart';
import 'package:pecunia/widgets/fields/app_switch.dart';
import 'package:pecunia/widgets/fields/currency_field.dart';
import 'package:pecunia/widgets/switch_language.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsNotifierProvider);
    final systemBottom = MediaQuery.paddingOf(context).bottom;
    final appLockEnabled = ref.watch(
      appLockNotifierProvider.select((s) => s.enabled),
    );

    return Scaffold(
      appBar: CustomAppBar(title: l10n.profileTitle),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 12, 16, systemBottom + 24),
        children: [
          _sectionHeader(context, l10n.profileAppearance),
          AppSpaces.v10,
          _settingsCard(
            context,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.profileTheme,
                    style: AppTextStyle.text12w600(
                      color: AppColors.neutralSecondary(context),
                    ),
                  ),
                  AppSpaces.v10,
                  AppSwitch<ThemeMode>(
                    outlinedActive: true,
                    onChange: (value) => ref
                        .read(settingsNotifierProvider.notifier)
                        .setThemeMode(value),
                    values: [
                      AppSwitchValue(
                        label: l10n.light,
                        value: ThemeMode.light,
                        icon: Icons.light_mode_outlined,
                      ),
                      AppSwitchValue(
                        label: l10n.dark,
                        value: ThemeMode.dark,
                        icon: Icons.dark_mode_rounded,
                      ),
                      AppSwitchValue(
                        label: l10n.themeSystem,
                        value: ThemeMode.system,
                        icon: Icons.brightness_auto_outlined,
                      ),
                    ],
                    value: settings.themeMode,
                  ),
                  AppSpaces.v16,
                  Text(
                    l10n.profileMainCurrency,
                    style: AppTextStyle.text12w600(
                      color: AppColors.neutralSecondary(context),
                    ),
                  ),
                  AppSpaces.v8,
                  CurrencyField(
                    semanticLabel: l10n.profileMainCurrency,
                    onChange: (value) => ref
                        .read(settingsNotifierProvider.notifier)
                        .setCurrency(value),
                    currency: settings.currency,
                  ),
                  AppSpaces.v12,
                  Divider(
                    height: 1,
                    thickness: 0.6,
                    color: AppColors.cardBorder(context),
                  ),
                  AppSpaces.v8,
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.profileLanguage,
                          style: AppTextStyle.text14w600(),
                        ),
                      ),
                      const SwitchLanguage(),
                    ],
                  ),
                  AppSpaces.v8,
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.appLockEnable,
                          style: AppTextStyle.text14w600(),
                        ),
                      ),
                      Switch.adaptive(
                        value: appLockEnabled,
                        onChanged: (enabled) =>
                            _onAppLockChanged(context, ref, l10n, enabled),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          AppSpaces.v24,
          _sectionHeader(context, l10n.profileManagement),
          AppSpaces.v10,
          _settingsCard(
            context,
            child: Column(
              children: [
                _navTile(
                  context,
                  icon: Icons.account_balance_wallet_outlined,
                  title: l10n.walletsButton,
                  onTap: () => context.push(AppRoute.wallets.path),
                ),
                _divider(context),
                _navTile(
                  context,
                  icon: Icons.category_outlined,
                  title: l10n.categoriesButton,
                  onTap: () => context.push(AppRoute.categories.path),
                ),
                _divider(context),
                _navTile(
                  context,
                  icon: Icons.cloud_download_outlined,
                  title: l10n.backupButton,
                  onTap: () => context.push(AppRoute.backup.path),
                ),
              ],
            ),
          ),
          AppSpaces.v24,
          _sectionHeader(context, l10n.profileAbout),
          AppSpaces.v10,
          _settingsCard(
            context,
            child: Column(
              children: [
                _navTile(
                  context,
                  icon: Icons.favorite_outline_rounded,
                  title: l10n.profileDonate,
                  onTap: () => context.push(AppRoute.donate.path),
                ),
                _divider(context),
                _navTile(
                  context,
                  icon: Icons.email_outlined,
                  title: l10n.profileSupport,
                  subtitle: AppConstants.supportEmail,
                  onTap: () => _launchUrl(context),
                ),
              ],
            ),
          ),
          AppSpaces.v24,
          Center(
            child: FutureBuilder<PackageInfo>(
              future: PackageInfo.fromPlatform(),
              builder: (context, snapshot) {
                final version =
                    snapshot.data?.version ?? AppConstants.appVersion;
                return Text(
                  '${AppConstants.appName} $version',
                  style: AppTextStyle.text12w400(
                    color: AppColors.neutralMuted(context),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onAppLockChanged(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n,
    bool enabled,
  ) async {
    if (!enabled) {
      await ref.read(appLockNotifierProvider.notifier).setEnabled(false);
      return;
    }

    final pinController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.appLockSetPinTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.appLockSetPinContent),
            AppSpaces.v16,
            TextField(
              controller: pinController,
              obscureText: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l10n.appLockPinLabel),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.dialogDeleteCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.appLockSavePin),
          ),
        ],
      ),
    );

    final pin = pinController.text.trim();
    pinController.dispose();
    if (confirmed != true || pin.length < 4) return;
    await ref.read(appLockNotifierProvider.notifier).setEnabled(true, pin: pin);
  }

  Widget _sectionHeader(BuildContext context, String title) => Semantics(
    header: true,
    child: Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: AppTextStyle.text15w600(
          color: AppColors.neutralSecondary(context),
        ),
      ),
    ),
  );

  Widget _settingsCard(BuildContext context, {required Widget child}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder(context)),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.025),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }

  Widget _divider(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 0.6,
      indent: 52,
      color: AppColors.cardBorder(context),
    );
  }

  Widget _navTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    final iconColor = AppColors.settingsIcon(context);
    final secondary = AppColors.neutralSecondary(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(icon, size: 22, color: iconColor),
                AppSpaces.h16,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: AppTextStyle.text15w600()),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: AppTextStyle.text12w400(color: secondary),
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.neutralMuted(context),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _launchUrl(BuildContext context) async {
    final Uri url = Uri.parse("mailto:${AppConstants.supportEmail}");
    if (!await launchUrl(url) && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).error)),
      );
    }
  }
}
