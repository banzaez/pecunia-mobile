import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/screen/home/home_controller.dart';
import 'package:pecunia/screen/home/widgets/current_wallet.dart';
import 'package:pecunia/screen/home/widgets/home_bottom_overlay.dart';
import 'package:pecunia/screen/home/widgets/home_error_listener.dart';
import 'package:pecunia/screen/home/widgets/home_top_overlay.dart';
import 'package:pecunia/screen/home/widgets/home_transaction_list.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/widgets/setting_wallet/setting_wallet.dart';
import 'package:pecunia/screen/home/widgets/home_header_button.dart';
import 'package:pecunia/widgets/list_edge_fade.dart';
import 'package:pecunia/widgets/skeleton_loader.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isInitializing = ref.watch(
      homeNotifierProvider.select((s) => s.isInitializing),
    );
    final currentWallet = ref.watch(
      homeNotifierProvider.select((s) => s.currentWallet),
    );
    final isSearching = ref.watch(
      homeNotifierProvider.select((s) => s.isSearching),
    );
    final isRoundUp = ref.watch(
      settingsNotifierProvider.select((s) => s.isRoundUp),
    );

    if (!isSearching && _searchController.text.isNotEmpty) {
      _searchController.clear();
    }

    return HomeErrorListener(
      child: isInitializing
          ? const HomeSkeletonScreen()
          : Scaffold(
              appBar: _appBar(context, currentWallet, isSearching),
              body: HomeScreenBody(isRoundUp: isRoundUp),
            ),
    );
  }

  AppBar _appBar(
    BuildContext context,
    Wallet? currentWallet,
    bool isSearching,
  ) {
    final l10n = AppLocalizations.of(context);

    return AppBar(
      toolbarHeight: 66,
      leadingWidth: 64,
      leading: Padding(
        padding: const EdgeInsets.only(left: 10),
        child: Center(child: SettingWallet(update: currentWallet)),
      ),
      title: isSearching
          ? TextField(
              controller: _searchController,
              autofocus: true,
              onChanged: (value) => ref
                  .read(homeNotifierProvider.notifier)
                  .setSearchQuery(value, l10n: l10n),
              style: AppTextStyle.text15w600(),
              decoration: InputDecoration(
                hintText: l10n.searchPlaceholder,
                hintStyle: AppTextStyle.text14w400(
                  color: AppColors.neutralMuted(context),
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 10,
                ),
              ),
            )
          : const CurrentWallet(),
      centerTitle: true,
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 10),
          child: Center(
            child: HomeHeaderButton(
              icon: isSearching ? Icons.close_rounded : Icons.search_rounded,
              tooltip: isSearching
                  ? l10n.bottomSheetClose
                  : l10n.searchPlaceholder,
              onPressed: () {
                if (isSearching) {
                  _searchController.clear();
                }
                ref.read(homeNotifierProvider.notifier).toggleSearch();
              },
            ),
          ),
        ),
      ],
    );
  }
}

class HomeScreenBody extends ConsumerWidget {
  const HomeScreenBody({
    super.key,
    required this.isRoundUp,
  });

  final bool isRoundUp;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragEnd: (details) {
          final velocity = details.primaryVelocity ?? 0;
          if (velocity.abs() < 280) return;
          ref
              .read(homeNotifierProvider.notifier)
              .stepWallet(velocity < 0 ? 1 : -1);
        },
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
      ),
    );
  }
}
