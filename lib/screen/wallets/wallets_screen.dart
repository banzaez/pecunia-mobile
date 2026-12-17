import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/currency_rate_notifier.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/home/home_controller.dart';
import 'package:pecunia/screen/home/widgets/home_header_button.dart';
import 'package:pecunia/screen/wallet_form/wallet_form_arguments.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/widgets/custom_app_bar.dart';
import 'package:pecunia/widgets/provider_error_listener.dart';
import 'package:pecunia/widgets/wallet_item.dart';

class WalletsScreen extends ConsumerStatefulWidget {
  const WalletsScreen({super.key});

  @override
  ConsumerState<WalletsScreen> createState() => _WalletsScreenState();
}

class _WalletsScreenState extends ConsumerState<WalletsScreen> {
  Map<int, double> _balances = const {};

  @override
  void initState() {
    super.initState();
    Future.microtask(_loadBalances);
  }

  Future<void> _loadBalances() async {
    final wallets = ref.read(walletNotifierProvider).wallets;
    final sql = ref.read(sqlProviderProvider);
    final futureDate = DateTime.now().add(const Duration(days: 36500));
    final byWallet = await sql.transactions.selectAllBalancesBefore(futureDate);
    final result = {for (final w in wallets) w.id: byWallet[w.id] ?? 0.0};
    if (mounted) {
      setState(() => _balances = result);
    }
  }

  String? _formatBalance(Wallet wallet, bool isRoundUp) => _balances[wallet.id]
      ?.formatCurrency(wallet.currency?.symbol, roundUp: isRoundUp);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wallets = ref.watch(walletNotifierProvider.select((s) => s.wallets));
    ref.listen(walletNotifierProvider.select((s) => s.wallets), (prev, next) {
      if (prev?.length != next.length) _loadBalances();
    });
    final currentWalletId = ref.watch(
      homeNotifierProvider.select((s) => s.currentWallet?.id),
    );
    final settings = ref.watch(settingsNotifierProvider);
    final isRoundUp = settings.isRoundUp;
    final mainCurrency = settings.currency;
    ref.watch(currencyRateNotifierProvider);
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

    String? totalSummaryText;
    if (wallets.isNotEmpty && _balances.isNotEmpty && mainCurrency != null) {
      final totalsByCurrency = <String, double>{};
      for (final w in wallets) {
        final code = w.currency?.code ?? mainCurrency.code;
        totalsByCurrency[code] =
            (totalsByCurrency[code] ?? 0) + (_balances[w.id] ?? 0);
      }
      final rateNotifier = ref.read(currencyRateNotifierProvider.notifier);
      if (!rateNotifier.hasMissingRates(totalsByCurrency, mainCurrency.code)) {
        final total = rateNotifier.convertTotal(
          totalsByCurrency,
          mainCurrency.code,
        );
        totalSummaryText = total.formatCurrency(
          mainCurrency.symbol,
          roundUp: isRoundUp,
        );
      }
    }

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
        itemCount: wallets.length + (totalSummaryText != null ? 1 : 0),
        itemBuilder: (_, index) {
          if (totalSummaryText != null && index == 0) {
            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow(context),
                borderRadius: AppRadius.lgAll,
                border: Border.all(color: AppColors.outlineVariant(context)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.analyticsAllWallets,
                    style: AppTextStyle.labelMd(
                      color: AppColors.onSurfaceVariant(context),
                    ),
                  ),
                  Text(
                    totalSummaryText,
                    style: AppTextStyle.monoTitleMd(
                      color: AppColors.onSurface(context),
                    ),
                  ),
                ],
              ),
            );
          }
          final walletIndex = totalSummaryText != null ? index - 1 : index;
          final wallet = wallets[walletIndex];
          return WalletItem(
            wallet: wallet,
            isEditing: false,
            isSelected: wallet.id == currentWalletId,
            balanceText: _formatBalance(wallet, isRoundUp),
            onTap: () {
              AppHaptics.selection();
              ref.read(homeNotifierProvider.notifier).selectWallet(wallet);
              if (context.canPop()) context.pop();
            },
            onEdit: () => _openWalletForm(context, ref, wallet: wallet),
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
    if (mounted) {
      await _loadBalances();
    }
  }
}
