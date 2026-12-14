import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/home/home_controller.dart';
import 'package:pecunia/screen/wallet_form/wallet_form_arguments.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/widgets/dialogs/dialog_choose_wallet.dart';

class CurrentWallet extends ConsumerWidget {
  const CurrentWallet({super.key});

  String _periodSubtitle(HomeState homeState, String locale) {
    final range = homeState.activeRange;
    if (homeState.period == HomePeriodType.custom &&
        homeState.customRange != null) {
      return '${range.start.formatDDMMM} – ${range.end.formatDDMMM}';
    }
    final raw = range.start.toFormat('LLLL yyyy', locale: locale);
    if (raw.isEmpty) return '';
    return raw[0].toUpperCase() + raw.substring(1);
  }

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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final locale = Localizations.localeOf(context).toString();
    final name = currentWallet?.name ?? '—';
    final subtitle = _periodSubtitle(homeState, locale);
    final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final muted = AppColors.neutralSecondary(context);

    return DialogChooseWallet(
      selectedWalletId: currentWallet?.id,
      onChanged: (value) {
        if (value != null) {
          ref.read(homeNotifierProvider.notifier).selectWallet(value);
        }
      },
      onCreateWallet: () => _createAndSelectWallet(context, ref),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.text18w700(
                      color: titleColor,
                    ).copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: muted,
                ),
              ],
            ),
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle.text12w400(color: muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
