import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/profile/widgets/app_lock_settings_card.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/widgets/fields/app_switch.dart';
import 'package:pecunia/widgets/fields/currency_field.dart';
import 'package:pecunia/widgets/settings_section.dart';
import 'package:pecunia/widgets/switch_language.dart';

class AppearanceSettingsCard extends ConsumerWidget {
  const AppearanceSettingsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsNotifierProvider);
    final primary = AppColors.primary(context);

    return SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.palette_outlined, size: 20, color: primary),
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
                    AppSwitchValue(label: l10n.light, value: ThemeMode.light),
                    AppSwitchValue(label: l10n.dark, value: ThemeMode.dark),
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
          const SettingsDivider(),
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
          const SettingsDivider(),
          SettingsNavTile(
            icon: Icons.tune_rounded,
            iconColor: primary,
            title: l10n.currencyRatesTitle,
            onTap: () => context.push(AppRoute.currencyRates.path),
          ),
          const SettingsDivider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Icon(Icons.language_rounded, size: 20, color: primary),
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
          const SettingsDivider(),
          const AppLockSettingsCard(),
        ],
      ),
    );
  }
}
