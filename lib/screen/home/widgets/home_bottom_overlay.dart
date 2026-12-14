import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/screen/home/home_controller.dart';
import 'package:pecunia/screen/home/widgets/wallet_dots.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/widgets/floating_bottom_nav.dart';

class HomeBottomOverlay extends ConsumerWidget {
  const HomeBottomOverlay({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentWalletId = ref.watch(
      homeNotifierProvider.select((s) => s.currentWallet?.id),
    );
    final wallets = ref.watch(walletNotifierProvider.select((s) => s.wallets));
    final currentIndex = wallets.indexWhere((e) => e.id == currentWalletId);
    final hasMultipleWallets = wallets.length > 1;

    return FloatingBottomNav(
      activeTab: FloatingNavTab.home,
      topWidget: hasMultipleWallets
          ? WalletDots(
              walletCount: wallets.length,
              currentIndex: currentIndex,
              onStep: (direction) {
                AppHaptics.selection();
                ref.read(homeNotifierProvider.notifier).stepWallet(direction);
              },
            )
          : null,
    );
  }
}
