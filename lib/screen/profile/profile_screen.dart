import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pecunia/l10n/app_localizations.dart';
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

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key, this.showBottomNav = true});

  final bool showBottomNav;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final systemBottom = MediaQuery.paddingOf(context).bottom;
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);

    return Scaffold(
      appBar: CustomAppBar(title: l10n.profileTitle, showBackButton: false),
      body: Stack(
        children: [
          Positioned.fill(
            child: ListView(
              padding: EdgeInsets.fromLTRB(16, 12, 16, systemBottom + 116),
              children: [
                SettingsSectionHeader(title: l10n.profileAppearance),
                const SizedBox(height: 8),
                const AppearanceSettingsCard(),
                const SizedBox(height: 20),
                SettingsSectionHeader(title: l10n.profileCurrencyAndRates),
                const SizedBox(height: 8),
                const CurrencySettingsCard(),
                const SizedBox(height: 20),
                SettingsSectionHeader(title: l10n.profileManagement),
                const SizedBox(height: 8),
                const ManagementSettingsCard(),
                const SizedBox(height: 20),
                SettingsSectionHeader(title: l10n.profileSecurity),
                const SizedBox(height: 8),
                const SettingsCard(child: AppLockSettingsCard()),
                const SizedBox(height: 20),
                SettingsSectionHeader(title: l10n.profileAbout),
                const SizedBox(height: 8),
                const AboutSettingsCard(),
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
