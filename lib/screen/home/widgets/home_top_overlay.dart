import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/screen/home/home_controller.dart';
import 'package:pecunia/screen/home/widgets/home_period_filter.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/widgets/total_header.dart';

class HomeTopOverlay extends ConsumerWidget {
  const HomeTopOverlay({super.key, required this.fadeHeight});

  final double fadeHeight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentWallet = ref.watch(
      homeNotifierProvider.select((s) => s.currentWallet),
    );
    final showBalance = currentWallet?.showBalance ?? false;
    final currencySymbol = currentWallet?.currency?.symbol;
    final isRoundUp = ref.watch(
      settingsNotifierProvider.select((s) => s.isRoundUp),
    );
    final periodTotal = ref.watch(
      homeNotifierProvider.select((s) => s.periodTotal),
    );
    final fallbackTotal = ref.watch(
      transactionNotifierProvider.select((s) => s.analyticsTotal),
    );
    final balanceHistory = ref.watch(
      homeNotifierProvider.select((s) => s.balanceHistory),
    );
    final total = periodTotal ?? fallbackTotal;

    final baseColor = AppColors.overlayBase(context);
    final panelColor = AppColors.panel(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ColoredBox(
          color: panelColor,
          child: Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onHorizontalDragEnd: (details) {
                    final velocity = details.primaryVelocity ?? 0;
                    if (velocity.abs() < 200) return;
                    ref
                        .read(homeNotifierProvider.notifier)
                        .stepWallet(velocity < 0 ? 1 : -1);
                  },
                  child: TotalHeader(
                    total: total,
                    isRoundUp: isRoundUp,
                    showBalance: showBalance,
                    currencySymbol: currencySymbol,
                    balanceHistory: balanceHistory ?? const [],
                  ),
                ),
                const SizedBox(height: 12),
                const HomePeriodFilter(),
              ],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [panelColor, baseColor.withValues(alpha: 0.0)],
            ),
          ),
          child: SizedBox(height: fadeHeight, width: double.infinity),
        ),
      ],
    );
  }
}
