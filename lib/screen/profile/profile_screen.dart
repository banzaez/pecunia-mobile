import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/screen/main_shell/shortcuts.dart';
import 'package:pecunia/screen/profile/widgets/about_settings_card.dart';
import 'package:pecunia/screen/profile/widgets/app_lock_settings_card.dart';
import 'package:pecunia/screen/profile/widgets/appearance_settings_card.dart';
import 'package:pecunia/screen/profile/widgets/currency_settings_card.dart';
import 'package:pecunia/screen/profile/widgets/management_settings_card.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_constants.dart';
import 'package:pecunia/widgets/custom_app_bar.dart';
import 'package:pecunia/widgets/floating_bottom_nav.dart';
import 'package:pecunia/widgets/list_edge_fade.dart';
import 'package:pecunia/widgets/settings_section.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key, this.showBottomNav = true});

  final bool showBottomNav;

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileState();
}

class _ProfileState extends ConsumerState<ProfileScreen> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final showBottomNav = widget.showBottomNav;
    final l10n = AppLocalizations.of(context);
    final systemBottom = MediaQuery.paddingOf(context).bottom;
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);

    bool match(List<String> words) =>
        words.any((s) => s.toLowerCase().contains(query));
    final actions = Shortcut.values
        .where((s) => match([s.label(l10n)]))
        .toList();
    final sections = <(String, List<String>, Widget)>[
      (
        l10n.profileAppearance,
        [l10n.profileTheme, l10n.profileLanguage, l10n.profileTitle],
        const AppearanceSettingsCard(),
      ),
      (
        l10n.profileCurrencyAndRates,
        [l10n.profileMainCurrency, l10n.currencyRatesTitle],
        const CurrencySettingsCard(),
      ),
      (
        l10n.profileManagement,
        [
          l10n.walletsButton,
          l10n.categoriesButton,
          l10n.recurringTitle,
          l10n.backupButton,
          l10n.uxBackup,
        ],
        const ManagementSettingsCard(),
      ),
      (
        l10n.profileSecurity,
        [l10n.appLockEnable, l10n.appLockPinLabel, l10n.appLockBiometricEnable],
        const SettingsCard(child: AppLockSettingsCard()),
      ),
      (
        l10n.profileAbout,
        [l10n.profileSupport, l10n.profileDonate],
        const AboutSettingsCard(),
      ),
    ].where((section) => match([section.$1, ...section.$2])).toList();
    return Scaffold(
      appBar: CustomAppBar(title: l10n.uxMore, showBackButton: false),
      body: Stack(
        children: [
          Positioned.fill(
            child: ListView(
              padding: EdgeInsets.fromLTRB(16, 12, 16, systemBottom + 116),
              children: [
                TextField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: MaterialLocalizations.of(context)
                        .searchFieldLabel,
                  ),
                  onChanged: (v) =>
                      setState(() => query = v.trim().toLowerCase()),
                ),
                if (actions.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        for (final action in actions)
                          ActionChip(
                            avatar: Icon(action.icon, size: 18),
                            label: Text(action.label(l10n)),
                            onPressed: () => action.open(context, ref),
                          ),
                      ],
                    ),
                  ),
                if (match([l10n.uxNav])) const ShortcutSettings(),
                if (sections.isEmpty && actions.isEmpty && !match([l10n.uxNav]))
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(l10n.searchNothingFound),
                  ),
                for (final section in sections) ...[
                  const SizedBox(height: 16),
                  SettingsSectionHeader(title: section.$1),
                  const SizedBox(height: 8),
                  section.$3,
                ],
                const SizedBox(height: 16),
                if (query.isEmpty)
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
          if (showBottomNav)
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
}
