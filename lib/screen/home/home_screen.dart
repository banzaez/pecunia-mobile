import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/app_lock_notifier.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/analytics/analytics_controller.dart';
import 'package:pecunia/screen/home/home_controller.dart';
import 'package:pecunia/screen/home/widgets/current_wallet.dart';
import 'package:pecunia/screen/home/widgets/first_steps.dart';
import 'package:pecunia/screen/home/widgets/home_bottom_overlay.dart';
import 'package:pecunia/screen/home/widgets/home_error_listener.dart';
import 'package:pecunia/screen/home/widgets/home_header_button.dart';
import 'package:pecunia/screen/home/widgets/home_period_filter.dart';
import 'package:pecunia/screen/home/widgets/home_transaction_list.dart';
import 'package:pecunia/screen/plan/plan_data.dart';
import 'package:pecunia/screen/plan/plan_screen.dart';
import 'package:pecunia/screen/transaction_form/transaction_form_arguments.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_motion.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/widgets/fields/pick_date/pick_date_type.dart';
import 'package:pecunia/widgets/list_edge_fade.dart';
import 'package:pecunia/widgets/search_app_bar.dart';
import 'package:pecunia/widgets/setting_wallet/setting_wallet.dart';
import 'package:pecunia/widgets/skeleton_loader.dart';
import 'package:pecunia/widgets/total_header.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key, this.showBottomNav = true});

  final bool showBottomNav;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  static const _quick = MethodChannel('pecunia/quick');
  TransactionType? _pending;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        ref.invalidate(planProvider);
        ref.read(homeNotifierProvider.notifier).processRecurring();
      },
    );
    if (Platform.isAndroid) {
      _quick.setMethodCallHandler((_) => _consumeQuickEntry());
      unawaited(_consumeQuickEntry());
    }
  }

  Future<void> _consumeQuickEntry() async {
    final type = await _quick.invokeMethod<String>('consume');
    if (!mounted || type == null) return;
    _pending = type == 'income'
        ? TransactionType.income
        : TransactionType.expense;
    _openWhenReady();
  }

  void _openWhenReady() {
    if (_pending == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _pending == null) return;
      final lock = ref.read(appLockNotifierProvider);
      if ((lock.enabled && !lock.unlocked) ||
          ref.read(transactionNotifierProvider).walletId <= 0) {
        return;
      }
      final type = _pending!;
      _pending = null;
      unawaited(
        context.push<void>(
          AppRoute.transactionForm.path,
          extra: TransactionFormArguments(type: type),
        ),
      );
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    if (Platform.isAndroid) _quick.setMethodCallHandler(null);
    _lifecycle.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(appLockNotifierProvider, (_, _) => _openWhenReady());
    ref.listen(
      transactionNotifierProvider.select((s) => s.walletId),
      (_, _) => _openWhenReady(),
    );
    final isInitializing = ref.watch(
      homeNotifierProvider.select((s) => s.isInitializing),
    );
    final currentWallet = ref.watch(
      homeNotifierProvider.select((s) => s.currentWallet),
    );
    if (currentWallet != null &&
        !isInitializing &&
        ref.read(sqlProviderProvider).isNewInstall) {
      ref.read(sqlProviderProvider).isNewInstall = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && ModalRoute.of(context)?.isCurrent == true) {
          showDialog<void>(
            context: context,
            builder: (_) => FirstSteps(currentWallet),
          );
        }
      });
    }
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
              extendBodyBehindAppBar: !isSearching,
              appBar: _appBar(context, currentWallet, isSearching),
              body: HomeScreenBody(
                isRoundUp: isRoundUp,
                showBottomNav: widget.showBottomNav,
              ),
            ),
    );
  }

  PreferredSizeWidget _appBar(
    BuildContext context,
    Wallet? currentWallet,
    bool isSearching,
  ) {
    final l10n = AppLocalizations.of(context);

    final PreferredSizeWidget appBar = isSearching
        ? SearchAppBar(
            key: const ValueKey('home_search_bar'),
            controller: _searchController,
            hintText: l10n.searchPlaceholder,
            onChanged: (value) => ref
                .read(homeNotifierProvider.notifier)
                .setSearchQuery(
                  value,
                  categoryNameOf: (cat) => cat.localizedName(l10n),
                ),
            onClose: () {
              _searchController.clear();
              ref.read(homeNotifierProvider.notifier).toggleSearch();
            },
          )
        : AppBar(
            key: const ValueKey('home_default_bar'),
            automaticallyImplyLeading: false,
            toolbarHeight: 72,
            titleSpacing: 16,
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            flexibleSpace: Column(
              children: [
                Expanded(
                  child: ColoredBox(
                    color: AppColors.surface(context),
                    child: const SizedBox.expand(),
                  ),
                ),
                const ListEdgeFade(height: 60, top: true),
              ],
            ),
            title: RepaintBoundary(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(32),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                    child: Container(
                      height: 56,
                      padding: const EdgeInsets.symmetric(horizontal: 7),
                      decoration: ShapeDecoration(
                        color: AppColors.surfaceContainerLowest(context)
                            .withValues(alpha: 0.92),
                        shape: StadiumBorder(
                          side: BorderSide(
                            color: AppColors.outlineVariant(context),
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          if (currentWallet != null)
                            SettingWallet(update: currentWallet),
                          const Expanded(child: CurrentWallet()),
                          HomeHeaderButton(
                            icon: Icons.search_rounded,
                            tooltip: l10n.searchPlaceholder,
                            onPressed: () => ref
                                .read(homeNotifierProvider.notifier)
                                .toggleSearch(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );

    return PreferredSize(
      preferredSize: appBar.preferredSize,
      child: AnimatedSwitcher(
        duration: AppMotion.stateChange,
        switchInCurve: AppMotion.ease,
        switchOutCurve: AppMotion.ease,
        child: appBar,
      ),
    );
  }
}

class HomeScreenBody extends ConsumerStatefulWidget {
  const HomeScreenBody({
    super.key,
    required this.isRoundUp,
    this.showBottomNav = true,
  });

  final bool isRoundUp;
  final bool showBottomNav;

  @override
  ConsumerState<HomeScreenBody> createState() => _HomeScreenBodyState();
}

class _HomeScreenBodyState extends ConsumerState<HomeScreenBody> {
  bool? _visibilityOverride;

  String _periodSubtitle(HomeState homeState, String locale) {
    final range = homeState.activeRange;
    if (homeState.period == HomePeriodType.custom &&
        homeState.customRange != null) {
      return formatDateRange(range.start, range.end, locale);
    }
    final raw = range.start.toFormat('LLLL yyyy', locale: locale);
    if (raw.isEmpty) return '';
    return raw[0].toUpperCase() + raw.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(
      homeNotifierProvider.select(
        (s) => (s.currentWallet?.id, s.currentWallet?.showBalance),
      ),
      (_, _) {
        setState(() => _visibilityOverride = null);
      },
    );
    final isRoundUp = widget.isRoundUp;
    final currentWallet = ref.watch(
      homeNotifierProvider.select((s) => s.currentWallet),
    );
    final showBalance =
        _visibilityOverride ?? currentWallet?.showBalance ?? false;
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
    final previousExpense = ref.watch(
      homeNotifierProvider.select((s) => s.previousMonthExpense),
    );
    final locale = Localizations.localeOf(context).toString();

    final systemBottom = MediaQuery.viewPaddingOf(context).bottom;
    final bottomPadding = 92.0 + systemBottom;
    const bottomFadeHeight = 96.0;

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
            footer: currentWallet == null
                ? null
                : Column(
                    children: [
                      PlanButton(currentWallet, visible: showBalance),
                      const GestureHint(),
                    ],
                  ),
            previousExpense: previousExpense,
            previousLabel: ref.watch(
              homeNotifierProvider.select((s) {
                final start = s.activeRange.start;
                return DateTime(
                  start.year,
                  start.month - 1,
                ).toFormat('LLLL yyyy', locale: locale);
              }),
            ),
            periodLabel: ref.watch(
              homeNotifierProvider.select((s) => _periodSubtitle(s, locale)),
            ),
            onAnalytics: () {
              final home = ref.read(homeNotifierProvider);
              final analytics = ref.read(analyticsNotifierProvider.notifier);
              if (home.period == HomePeriodType.custom &&
                  home.customRange != null) {
                analytics.setCustomRange(
                  DateTimeRange(
                    start: home.customRange!.start,
                    end: home.customRange!.end,
                  ),
                );
              } else {
                analytics.setDate(home.activeRange.start, DateType.month);
              }
              context.push(AppRoute.analytics.path);
            },
            isRoundUp: isRoundUp,
            showBalance: showBalance,
            onToggleBalance: () =>
                setState(() => _visibilityOverride = !showBalance),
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
      child: Stack(
        children: [
          Positioned.fill(
            child: FocusTraversalOrder(
              order: const NumericFocusOrder(1),
              child: HomeTransactionList(
                isRoundUp: isRoundUp,
                topPadding: MediaQuery.paddingOf(context).top + 8,
                bottomPadding: bottomPadding,
                topHeader: topHeader,
                showAmounts: showBalance,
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
          if (widget.showBottomNav)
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
    );
  }
}
