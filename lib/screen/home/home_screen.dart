import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/home/home_controller.dart';
import 'package:pecunia/screen/home/widgets/current_wallet.dart';
import 'package:pecunia/screen/home/widgets/home_bottom_overlay.dart';
import 'package:pecunia/screen/home/widgets/home_error_listener.dart';
import 'package:pecunia/screen/home/widgets/home_top_overlay.dart';
import 'package:pecunia/screen/home/widgets/home_transaction_list.dart';
import 'package:pecunia/widgets/setting_wallet/setting_wallet.dart';
import 'package:pecunia/screen/home/widgets/home_header_button.dart';
import 'package:pecunia/widgets/list_edge_fade.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeState = ref.watch(homeNotifierProvider);
    final isRoundUp = ref.watch(
      settingsNotifierProvider.select((s) => s.isRoundUp),
    );

    return HomeErrorListener(
      child: homeState.isInitializing
          ? const Material(child: Center(child: CircularProgressIndicator()))
          : Scaffold(
              appBar: _appBar(context, homeState),
              body: HomeScreenBody(isRoundUp: isRoundUp, homeState: homeState),
            ),
    );
  }

  AppBar _appBar(BuildContext context, HomeState homeState) {
    final l10n = AppLocalizations.of(context);

    return AppBar(
      toolbarHeight: 66,
      leadingWidth: 64,
      leading: Padding(
        padding: const EdgeInsets.only(left: 10),
        child: Center(child: SettingWallet(update: homeState.currentWallet)),
      ),
      title: const CurrentWallet(),
      centerTitle: true,
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 10),
          child: Center(
            child: HomeHeaderButton(
              icon: Icons.bar_chart_rounded,
              tooltip: l10n.analyticsTitle,
              onPressed: () => context.push(AppRoute.analytics.path),
            ),
          ),
        ),
      ],
    );
  }
}

class HomeScreenBody extends StatelessWidget {
  const HomeScreenBody({
    super.key,
    required this.isRoundUp,
    required this.homeState,
  });

  final bool isRoundUp;
  final HomeState homeState;

  @override
  Widget build(BuildContext context) {
    const topFadeHeight = 20.0;
    const listInsetTrim = 8.0;

    // TotalHeader (~104) + gap (12) + HomePeriodFilter (40) + vertical padding (16)
    const topContentHeight = 172.0;
    const topOverlayHeight = topContentHeight + topFadeHeight * 0.5;

    final systemBottom = MediaQuery.viewPaddingOf(context).bottom;
    final bottomPadding = 132.0 + systemBottom;
    const bottomFadeHeight = 140.0;

    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Stack(
        children: [
          Positioned.fill(
            child: FocusTraversalOrder(
              order: const NumericFocusOrder(2),
              child: HomeTransactionList(
                isRoundUp: isRoundUp,
                topPadding: topOverlayHeight - listInsetTrim,
                bottomPadding: bottomPadding,
              ),
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: bottomFadeHeight,
            child: ListEdgeFade(height: bottomFadeHeight, forBottomNav: true),
          ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FocusTraversalOrder(
              order: NumericFocusOrder(3),
              child: HomeBottomOverlay(),
            ),
          ),
          const Positioned(
            left: 0,
            right: 0,
            top: 0,
            child: FocusTraversalOrder(
              order: NumericFocusOrder(1),
              child: HomeTopOverlay(fadeHeight: topFadeHeight),
            ),
          ),
        ],
      ),
    );
  }
}
