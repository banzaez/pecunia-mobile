import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/screen/home/home_controller.dart';
import 'package:pecunia/screen/home/widgets/current_wallet.dart';
import 'package:pecunia/screen/home/widgets/home_bottom_overlay.dart';
import 'package:pecunia/screen/home/widgets/home_error_listener.dart';
import 'package:pecunia/screen/home/widgets/home_header_button.dart';
import 'package:pecunia/screen/home/widgets/home_period_filter.dart';
import 'package:pecunia/screen/home/widgets/home_transaction_list.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/widgets/list_edge_fade.dart';
import 'package:pecunia/widgets/setting_wallet/setting_wallet.dart';
import 'package:pecunia/widgets/skeleton_loader.dart';
import 'package:pecunia/widgets/total_header.dart';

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

    if (isSearching) {
      return AppBar(
        toolbarHeight: 64,
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        title: Row(
          children: [
            Expanded(
              child: Container(
                height: 42,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLowest(context),
                  borderRadius: BorderRadius.circular(9999),
                  border: Border.all(
                    color: AppColors.outlineVariant(context),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.search_rounded,
                      size: 18,
                      color: AppColors.onSurfaceVariant(context),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        autofocus: true,
                        onChanged: (value) => ref
                            .read(homeNotifierProvider.notifier)
                            .setSearchQuery(value, l10n: l10n),
                        style: AppTextStyle.bodyMd(
                          color: AppColors.onSurface(context),
                        ),
                        decoration: InputDecoration(
                          hintText: l10n.searchPlaceholder,
                          hintStyle: AppTextStyle.bodyMd(
                            color: AppColors.onSurfaceVariant(context),
                          ),
                          filled: false,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () {
                _searchController.clear();
                ref.read(homeNotifierProvider.notifier).toggleSearch();
              },
              child: Text(
                l10n.bottomSheetClose,
                style: AppTextStyle.labelMd(
                  color: AppColors.primary(context),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return AppBar(
      toolbarHeight: 64,
      leadingWidth: 64,
      leading: Padding(
        padding: const EdgeInsets.only(left: 16),
        child: Center(child: SettingWallet(update: currentWallet)),
      ),
      title: const CurrentWallet(),
      centerTitle: true,
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Center(
            child: HomeHeaderButton(
              icon: Icons.search_rounded,
              tooltip: l10n.searchPlaceholder,
              onPressed: () =>
                  ref.read(homeNotifierProvider.notifier).toggleSearch(),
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
    final currentWallet = ref.watch(
      homeNotifierProvider.select((s) => s.currentWallet),
    );
    final showBalance = currentWallet?.showBalance ?? false;
    final currencySymbol = currentWallet?.currency?.symbol;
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

    final systemBottom = MediaQuery.viewPaddingOf(context).bottom;
    final bottomPadding = 132.0 + systemBottom;
    const bottomFadeHeight = 140.0;

    final topHeader = Column(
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
        const SizedBox(height: 8),
      ],
    );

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
                order: const NumericFocusOrder(1),
                child: HomeTransactionList(
                  isRoundUp: isRoundUp,
                  topPadding: 8,
                  bottomPadding: bottomPadding,
                  topHeader: topHeader,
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
                order: NumericFocusOrder(2),
                child: HomeBottomOverlay(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
