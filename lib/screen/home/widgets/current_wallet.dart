import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/home/home_controller.dart';
import 'package:pecunia/screen/wallet_form/wallet_form_arguments.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/widgets/dialogs/dialog_choose_wallet.dart';

class CurrentWallet extends ConsumerWidget {
  const CurrentWallet({super.key});

  Future<void> _createAndSelectWallet(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final existingIds = ref
        .read(walletNotifierProvider)
        .wallets
        .map((w) => w.id)
        .toSet();
    final defaultCurrency = ref.read(settingsNotifierProvider).currency;

    final created = await context.push<bool>(
      AppRoute.walletForm.path,
      extra: WalletFormArguments(defaultCurrency: defaultCurrency),
    );
    if (created != true || !context.mounted) return;

    final updatedWallets = ref.read(walletNotifierProvider).wallets;
    final newWallet = updatedWallets
        .where((w) => !existingIds.contains(w.id))
        .lastOrNull;
    if (newWallet != null) {
      ref.read(homeNotifierProvider.notifier).selectWallet(newWallet);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeNotifierProvider);
    final currentWallet = homeState.currentWallet;
    final wallets = ref.watch(walletNotifierProvider.select((s) => s.wallets));
    final name = currentWallet?.name ?? '—';

    final titleColor = AppColors.onSurface(context);
    final muted = AppColors.onSurfaceVariant(context);

    final index = wallets.indexWhere(
      (wallet) => wallet.id == currentWallet?.id,
    );
    final canSwitch = wallets.length > 1 && index >= 0;
    final labels = MaterialLocalizations.of(context);

    Widget arrow(bool next) {
      final enabled = next ? index < wallets.length - 1 : index > 0;
      return IconButton(
        constraints: const BoxConstraints.tightFor(width: 40, height: 48),
        style: IconButton.styleFrom(
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        tooltip: next ? labels.nextPageTooltip : labels.previousPageTooltip,
        icon: Icon(
          next ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
        ),
        color: titleColor,
        onPressed: enabled
            ? () => ref
                  .read(homeNotifierProvider.notifier)
                  .stepWallet(next ? 1 : -1)
            : null,
      );
    }

    return Row(
      children: [
        if (canSwitch) arrow(false),
        Expanded(
          child: Center(
            child: DialogChooseWallet(
              selectedWalletId: currentWallet?.id,
              onChanged: (value) {
                if (value != null) {
                  ref.read(homeNotifierProvider.notifier).selectWallet(value);
                }
              },
              onCreateWallet: () => _createAndSelectWallet(context, ref),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 18,
                      color: AppColors.primary(context),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyle.titleMd(color: titleColor),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.expand_more_rounded, size: 18, color: muted),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (canSwitch) arrow(true),
      ],
    );
  }
}
