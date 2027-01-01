import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/screen/main_shell/shortcuts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/widgets/floating_bottom_nav.dart';

class MainShellScreen extends StatelessWidget {
  const MainShellScreen({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final activeTab = FloatingNavTab.values[navigationShell.currentIndex];
    return PopScope(
      canPop: navigationShell.currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && navigationShell.currentIndex != 0) {
          navigationShell.goBranch(0);
        }
      },
      child: Stack(
        children: [
          Positioned.fill(child: navigationShell),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: FloatingBottomNav(
              activeTab: activeTab,
              onTabSelected: (tab) {
                if (tab.index != navigationShell.currentIndex) {
                  navigationShell.goBranch(tab.index);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class MainShellPager extends ConsumerStatefulWidget {
  const MainShellPager({
    super.key,
    required this.navigationShell,
    required this.children,
  });

  final StatefulNavigationShell navigationShell;
  final List<Widget> children;

  @override
  ConsumerState<MainShellPager> createState() => _MainShellPagerState();
}

class _MainShellPagerState extends ConsumerState<MainShellPager> {
  late final PageController _pageController;
  int? _programmaticTargetPage;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(
      initialPage: widget.navigationShell.currentIndex,
    );
  }

  @override
  void didUpdateWidget(covariant MainShellPager oldWidget) {
    super.didUpdateWidget(oldWidget);
    final targetIndex = widget.navigationShell.currentIndex;
    if (targetIndex != oldWidget.navigationShell.currentIndex) {
      _animateToPage(targetIndex);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _animateToPage(int targetPage) async {
    if (!_pageController.hasClients) return;
    final page = _pageController.page;
    if (page == null || page.round() == targetPage) return;
    if ((page.round() - targetPage).abs() > 1 ||
        MediaQuery.disableAnimationsOf(context)) {
      _pageController.jumpToPage(targetPage);
      return;
    }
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

  void _onPageChanged(int index) {
    if (_programmaticTargetPage != null && index != _programmaticTargetPage) {
      return;
    }
    if (index != widget.navigationShell.currentIndex) {
      AppHaptics.selection();
      if (_programmaticTargetPage == null) {
        widget.navigationShell.goBranch(index);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final shortcuts = ref.watch(shortcutsProvider);
    final standard =
        shortcuts.first == Shortcut.lists && shortcuts.last == Shortcut.loans;
    return PageView(
      physics: standard ? null : const NeverScrollableScrollPhysics(),
      controller: _pageController,
      onPageChanged: _onPageChanged,
      children: [
        for (final child in widget.children) _KeepAlivePage(child: child),
      ],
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
