import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/widgets/custom_app_bar.dart';
import 'package:pecunia/widgets/fields/app_switch.dart';
import 'package:pecunia/widgets/fields/currency_field.dart';
import 'package:pecunia/widgets/switch_language.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsNotifierProvider);

    return Scaffold(
      appBar: CustomAppBar(title: l10n.settingsTitle),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
          child: Center(
            child: Column(
              children: [
                AppSwitch<ThemeMode>(
                  onChange: (value) => ref
                      .read(settingsNotifierProvider.notifier)
                      .setThemeMode(value),
                  values: [
                    AppSwitchValue(label: l10n.light, value: ThemeMode.light),
                    AppSwitchValue(label: l10n.dark, value: ThemeMode.dark),
                  ],
                  value: settings.themeMode,
                ),
                Text(l10n.profileTheme),
                AppSpaces.v24,
                CurrencyField(
                  onChange: (value) => ref
                      .read(settingsNotifierProvider.notifier)
                      .setCurrency(value),
                  currency: settings.currency,
                ),
                Text(l10n.profileMainCurrency),
                AppSpaces.v24,
                const SwitchLanguage(),
                Text(l10n.settingsLanguage),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
