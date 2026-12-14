import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/home/home_controller.dart';
import 'package:pecunia/screen/home/widgets/home_header_button.dart';
import 'package:pecunia/screen/wallet_form/wallet_form_arguments.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/widgets/custom_app_bar.dart';
import 'package:pecunia/widgets/provider_error_listener.dart';
import 'package:pecunia/widgets/wallet_item.dart';

class WalletsScreen extends ConsumerWidget {
  const WalletsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final wallets = ref.watch(walletNotifierProvider.select((s) => s.wallets));
    final currentWalletId = ref.watch(
      homeNotifierProvider.select((s) => s.currentWallet?.id),
    );
    final systemBottom = MediaQuery.paddingOf(context).bottom;
    final primary = AppColors.primary(context);
    final onPrimary = AppColors.onPrimary(context);

    listenProviderError(
      ref,
      context,
      provider: walletNotifierProvider,
      selectError: (state) => (state as WalletState?)?.error,
      clearError: () => ref.read(walletNotifierProvider.notifier).clearError(),
      formatError: formatWalletError,
    );

    return Scaffold(
      appBar: CustomAppBar(
        title: l10n.walletsTitle,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Center(
              child: HomeHeaderButton(
                icon: Icons.add_rounded,
                tooltip: l10n.settingWalletButtonAdd,
                backgroundColor: primary,
                iconColor: onPrimary,
                borderColor: primary,
                onPressed: () => _openWalletForm(context, ref),
              ),
            ),
          ),
        ],
      ),
      body: ListView.builder(
        padding: EdgeInsets.fromLTRB(16, 12, 16, systemBottom + 24),
        itemCount: wallets.length,
        itemBuilder: (_, index) {
          final wallet = wallets[index];
          return WalletItem(
            wallet: wallet,
            isEditing: false,
            isSelected: wallet.id == currentWalletId,
            showChevron: true,
            onTap: () => _openWalletForm(context, ref, wallet: wallet),
          );
        },
      ),
    );
  }

  Future<void> _openWalletForm(
    BuildContext context,
    WidgetRef ref, {
    Wallet? wallet,
  }) async {
    final defaultCurrency = ref.read(settingsNotifierProvider).currency;
    await context.push<bool>(
      AppRoute.walletForm.path,
      extra: WalletFormArguments(
        wallet: wallet,
        defaultCurrency: defaultCurrency,
      ),
    );
  }
}
