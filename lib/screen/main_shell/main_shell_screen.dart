import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/home/home_controller.dart';
import 'package:pecunia/screen/home/home_screen.dart';
import 'package:pecunia/screen/home/widgets/wallet_dots.dart';
import 'package:pecunia/screen/lists/lists_screen.dart';
import 'package:pecunia/screen/loans/loans_screen.dart';
import 'package:pecunia/screen/profile/profile_screen.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/widgets/floating_bottom_nav.dart';

class MainShellScreen extends ConsumerStatefulWidget {
  const MainShellScreen({super.key, required this.location});

  final String location;

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen> {
  late FloatingNavTab _activeTab;
  late final PageController _pageController;
  int? _programmaticTargetPage;

  @override
  void initState() {
    super.initState();
    _activeTab = _tabForLocation(widget.location);
    _pageController = PageController(initialPage: _activeTab.index);
  }

  @override
  void didUpdateWidget(covariant MainShellScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.location != oldWidget.location) {
      final target = _tabForLocation(widget.location);
      if (target != _activeTab) {
        _animateToTab(target, syncRouter: false);
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  FloatingNavTab _tabForLocation(String location) {
    if (location == AppRoute.lists.path) return FloatingNavTab.lists;
    if (location == AppRoute.loans.path) return FloatingNavTab.loans;
    if (location == AppRoute.profile.path) return FloatingNavTab.profile;
    return FloatingNavTab.home;
  }

  String _pathForTab(FloatingNavTab tab) => switch (tab) {
    FloatingNavTab.home => AppRoute.home.path,
    FloatingNavTab.lists => AppRoute.lists.path,
    FloatingNavTab.loans => AppRoute.loans.path,
    FloatingNavTab.profile => AppRoute.profile.path,
  };

  void _syncRouterLocation(FloatingNavTab tab) {
    if (!mounted) return;
    final router = GoRouter.maybeOf(context);
    if (router == null) return;
    final targetPath = _pathForTab(tab);
    if (router.routeInformationProvider.value.uri.path != targetPath) {
      router.go(targetPath);
    }
  }

  Future<void> _animateToTab(
    FloatingNavTab target, {
    required bool syncRouter,
  }) async {
    setState(() => _activeTab = target);
    if (_pageController.hasClients) {
      final targetPage = target.index;
      _programmaticTargetPage = targetPage;
      try {
        await _pageController.animateToPage(
          targetPage,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
      } finally {
        if (_programmaticTargetPage == targetPage) {
          _programmaticTargetPage = null;
        }
      }
    }
    if (syncRouter) {
      _syncRouterLocation(target);
    }
  }

  void _onTabSelected(FloatingNavTab target) {
    if (target == _activeTab) return;
    _animateToTab(target, syncRouter: true);
  }

  void _onPageChanged(int index) {
    if (_programmaticTargetPage != null && index != _programmaticTargetPage) {
      return;
    }
    final target = FloatingNavTab.values[index];
    if (target != _activeTab) {
      AppHaptics.selection();
      setState(() => _activeTab = target);
    }
    if (_programmaticTargetPage == null) {
      _syncRouterLocation(target);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasMultipleWallets = ref.watch(
      walletNotifierProvider.select((s) => s.wallets.length > 1),
    );

    return PopScope(
      canPop: _activeTab == FloatingNavTab.home,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && _activeTab != FloatingNavTab.home) {
          _onTabSelected(FloatingNavTab.home);
        }
      },
      child: Stack(
        children: [
          Positioned.fill(
            child: PageView(
              controller: _pageController,
              onPageChanged: _onPageChanged,
              children: const [
                _KeepAlivePage(child: HomeScreen(showBottomNav: false)),
                _KeepAlivePage(child: ListsScreen(showBottomNav: false)),
                _KeepAlivePage(child: LoansScreen(showBottomNav: false)),
                _KeepAlivePage(child: ProfileScreen(showBottomNav: false)),
              ],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FloatingBottomNav(
              activeTab: _activeTab,
              onTabSelected: _onTabSelected,
              topWidget: _activeTab == FloatingNavTab.home && hasMultipleWallets
                  ? const _HomeWalletDots()
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeWalletDots extends ConsumerWidget {
  const _HomeWalletDots();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentWalletId = ref.watch(
      homeNotifierProvider.select((s) => s.currentWallet?.id),
    );
    final wallets = ref.watch(walletNotifierProvider.select((s) => s.wallets));
    final currentIndex = wallets.indexWhere((e) => e.id == currentWalletId);

    return WalletDots(
      walletCount: wallets.length,
      currentIndex: currentIndex,
      onStep: (direction) {
        AppHaptics.selection();
        ref.read(homeNotifierProvider.notifier).stepWallet(direction);
      },
    );
  }
}

class _KeepAlivePage extends StatefulWidget {
  const _KeepAlivePage({required this.child});

  final Widget child;

  @override
  State<_KeepAlivePage> createState() => _KeepAlivePageState();
}

class _KeepAlivePageState extends State<_KeepAlivePage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
