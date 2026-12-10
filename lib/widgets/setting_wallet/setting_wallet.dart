import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/home/widgets/home_header_button.dart';
import 'package:pecunia/screen/wallet_form/wallet_form_arguments.dart';
import 'package:pecunia/styles/app_text_style.dart';

class SettingWallet extends ConsumerWidget {
  const SettingWallet({super.key, this.update});

  final Wallet? update;

  @override
  Widget build(BuildContext context, WidgetRef ref) => update == null
      ? TextButton.icon(
          onPressed: () => _setting(context, ref),
          icon: const Icon(Icons.add_circle),
          label: Text(
            AppLocalizations.of(context).settingWalletButtonAdd,
            style: AppTextStyle.text14w400(),
          ),
        )
      : HomeHeaderButton(
          icon: Icons.tune_rounded,
          tooltip: AppLocalizations.of(context).settingWalletTitleUpdate,
          onPressed: () => _setting(context, ref),
        );

  Future<void> _setting(BuildContext context, WidgetRef ref) async {
    final defaultCurrency = ref.read(settingsNotifierProvider).currency;
    await context.push<bool>(
      AppRoute.walletForm.path,
      extra: WalletFormArguments(
        wallet: update,
        defaultCurrency: defaultCurrency,
      ),
    );
  }
}
