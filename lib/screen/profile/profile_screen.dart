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
  final _search = TextEditingController();
  late final _package = PackageInfo.fromPlatform();
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showBottomNav = widget.showBottomNav;
    final l10n = AppLocalizations.of(context);
    final systemBottom = MediaQuery.paddingOf(context).bottom;
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);

    bool match(List<String> words) =>
        words.any((s) => s.toLowerCase().contains(query));
    final pinned = showBottomNav
        ? const [Shortcut.lists, Shortcut.loans]
        : ref.watch(shortcutsProvider);
    final actions = Shortcut.values
        .where((s) => query.isNotEmpty || !pinned.contains(s))
        .where((s) => match([s.label(l10n)]))
        .toList();
    final sections = <(String, List<String>, Widget, IconData)>[
      (
        l10n.profileAppearance,
        [l10n.profileTheme, l10n.profileLanguage, l10n.profileTitle],
        const AppearanceSettingsCard(),
        Icons.palette_outlined,
      ),
      (
        l10n.profileCurrencyAndRates,
        [l10n.profileMainCurrency, l10n.currencyRatesTitle],
        const CurrencySettingsCard(),
        Icons.currency_exchange_rounded,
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
        Icons.account_balance_wallet_outlined,
      ),
      (
        l10n.profileSecurity,
        [l10n.appLockEnable, l10n.appLockPinLabel, l10n.appLockBiometricEnable],
        const SettingsCard(child: AppLockSettingsCard()),
        Icons.lock_outline_rounded,
      ),
      (
        l10n.profileAbout,
        [l10n.profileSupport, l10n.profileDonate],
        const AboutSettingsCard(),
        Icons.info_outline_rounded,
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
                  controller: _search,
                  decoration: InputDecoration(
                    suffixIcon: query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: MaterialLocalizations.of(context)
                                .clearButtonTooltip,
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _search.clear();
                              setState(() => query = '');
                            },
                          ),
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
                          if (MediaQuery.textScalerOf(context).scale(14) > 20)
                            OutlinedButton.icon(
                              icon: Icon(action.icon, size: 18),
                              label: Text(
                                action.label(l10n),
                                textAlign: TextAlign.start,
                              ),
                              style: OutlinedButton.styleFrom(
                                alignment: AlignmentDirectional.centerStart,
                                minimumSize: const Size.fromHeight(48),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                              ),
                              onPressed: () => action.open(context, ref),
                            )
                          else
                            ActionChip(
                              avatar: Icon(action.icon, size: 18),
                              label: Text(action.label(l10n)),
                              onPressed: () => action.open(context, ref),
                            ),
                      ],
                    ),
                  ),
                if (query.isEmpty) ...[
                  const SizedBox(height: 8),
                  SettingsSectionHeader(title: l10n.profileTitle),
                  const SizedBox(height: 8),
                ],
                if (match([l10n.uxNav]) || sections.isNotEmpty)
                  SettingsCard(
                    child: Material(
                      type: MaterialType.transparency,
                      child: Column(
                        children: [
                          if (match([l10n.uxNav])) const ShortcutSettings(),
                          for (final section in sections) ...[
                            if (section != sections.first ||
                                match([l10n.uxNav]))
                              const SettingsDivider(),
                            ExpansionTile(
                              key: PageStorageKey((
                                section.$1,
                                query.isNotEmpty,
                              )),
                              initiallyExpanded: query.isNotEmpty,
                              shape: const Border(),
                              collapsedShape: const Border(),
                              leading: Icon(
                                section.$4,
                                color: AppColors.primary(context),
                                size: 20,
                              ),
                              title: Text(
                                section.$1,
                                style: AppTextStyle.titleMd(
                                  color: AppColors.onSurface(context),
                                ),
                              ),
                              subtitle:
                                  section.$4 ==
                                      Icons.account_balance_wallet_outlined
                                  ? Text(
                                      [
                                        l10n.walletsButton,
                                        l10n.categoriesButton,
                                        l10n.backupButton,
                                      ].join(' · '),
                                      style: AppTextStyle.bodySm(
                                        color: onSurfaceVariant,
                                      ),
                                    )
                                  : null,
                              childrenPadding: const EdgeInsets.fromLTRB(
                                8,
                                0,
                                8,
                                10,
                              ),
                              children: [section.$3],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                if (sections.isEmpty && actions.isEmpty && !match([l10n.uxNav]))
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(l10n.searchNothingFound),
                  ),

                const SizedBox(height: 16),
                if (query.isEmpty)
                  Center(
                    child: FutureBuilder<PackageInfo>(
                      future: _package,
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
