import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/providers/transaction_session.dart';
import 'package:pecunia/screen/home/home_controller.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/amount_search.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/util/transaction_undo_helper.dart';
import 'package:pecunia/widgets/empty_state_view.dart';
import 'package:pecunia/widgets/nav_icons.dart';
import 'package:pecunia/widgets/setting_transaction/setting_transaction.dart';
import 'package:pecunia/widgets/skeleton_loader.dart';
import 'package:pecunia/widgets/staggered_fade_in.dart';
import 'package:pecunia/widgets/transaction_item.dart';

class DayGroup {
  DayGroup({
    required this.date,
    required this.dayTotal,
    required this.transactions,
  });

  final DateTime date;
  final double dayTotal;
  final List<Transaction> transactions;
}

class HomeTransactionList extends ConsumerStatefulWidget {
  const HomeTransactionList({
    super.key,
    required this.isRoundUp,
    required this.topPadding,
    required this.bottomPadding,
    this.topHeader,
    this.showAmounts = true,
  });

  final bool isRoundUp;
  final double topPadding;
  final double bottomPadding;
  final Widget? topHeader;
  final bool showAmounts;

  @override
  ConsumerState<HomeTransactionList> createState() =>
      _HomeTransactionListState();
}

class _HomeTransactionListState extends ConsumerState<HomeTransactionList> {
  final _scrollController = ScrollController();
  List<Transaction>? _cachedTransactions;
  List<DayGroup> _cachedGroups = const [];

  List<DayGroup> _getGroups(List<Transaction> transactions) {
    if (identical(_cachedTransactions, transactions)) {
      return _cachedGroups;
    }
    _cachedTransactions = transactions;
    _cachedGroups = _buildDayGroups(transactions);
    return _cachedGroups;
  }

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      if (ref.read(homeNotifierProvider).searchQuery.trim().isNotEmpty) {
        ref.read(homeNotifierProvider.notifier).loadMoreSearch();
      } else {
        ref.read(transactionNotifierProvider.notifier).loadMore();
      }
    }
  }

  Future<void> _repeatTransaction(Transaction tx) async {
    AppHaptics.selection();
    final loan = await ref.read(sqlProviderProvider).loans.linkedLoan(tx.id);
    if (!mounted || loan != null) return;
    await SettingTransaction.setting(
      context,
      tx.type,
      tx.copyWith(id: 0, createdAt: DateTime.now()),
    );
  }

  Future<bool> _deleteTransaction(Transaction transaction) async {
    final homeNotifier = ref.read(homeNotifierProvider.notifier);
    final rows = await deleteTransactionWithUndo(
      context,
      ref,
      transaction.id,
      bottomMargin: 108,
    );
    if (mounted) {
      for (final row in rows) {
        homeNotifier.removeTransactionOptimistically(row.id);
      }
    }
    return rows.isNotEmpty;
  }

  List<Transaction> _applyFilters(
    List<Transaction> transactions,
    String searchQuery,
    TransactionType? typeFilter,
    AppLocalizations l10n,
  ) {
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty && typeFilter == null) {
      return transactions;
    }
    final amount = AmountSearch(query);
    return transactions.where((t) {
      if (typeFilter == TransactionType.expense && t.amount >= 0) return false;
      if (typeFilter == TransactionType.income && t.amount <= 0) return false;
      if (query.isEmpty) return true;
      final categoryName = t.category?.localizedName(l10n).toLowerCase() ?? '';
      final subcategoryName =
          t.subcategory?.localizedName(l10n).toLowerCase() ?? '';
      final desc = t.description.toLowerCase();

      return categoryName.contains(query) ||
          subcategoryName.contains(query) ||
          desc.contains(query) ||
          amount.matches(t.amount);
    }).toList();
  }

  List<DayGroup> _buildDayGroups(List<Transaction> transactions) {
    final groups = <DayGroup>[];
    if (transactions.isEmpty) return groups;

    DateTime? currentDay;
    final dayTransactions = <Transaction>[];

    void addCurrentGroup() {
      if (dayTransactions.isEmpty || currentDay == null) return;
      final dayTotal = dayTransactions.fold<double>(
        0,
        (sum, t) => sum + t.amount,
      );
      groups.add(
        DayGroup(
          date: currentDay,
          dayTotal: dayTotal,
          transactions: List<Transaction>.unmodifiable(dayTransactions),
        ),
      );
      dayTransactions.clear();
    }

    for (final t in transactions) {
      final tDate = DateTime(
        t.createdAt.year,
        t.createdAt.month,
        t.createdAt.day,
      );
      if (currentDay == null) {
        currentDay = tDate;
        dayTransactions.add(t);
      } else if (currentDay == tDate) {
        dayTransactions.add(t);
      } else {
        addCurrentGroup();
        currentDay = tDate;
        dayTransactions.add(t);
      }
    }
    addCurrentGroup();

    return groups;
  }

  String _formatHeaderDate(
    DateTime date,
    AppLocalizations l10n,
    String locale,
  ) {
    if (date.isToday) {
      return '${l10n.dateToday}, ${date.formatDDMMM}';
    }
    if (date.isYesterday) {
      return '${l10n.dateYesterday}, ${date.formatDDMMM}';
    }
    try {
      return date.formatDDMMM;
    } catch (_) {
      return date.formatDDMMSYYYY;
    }
  }

  String _formatDayTotal(double dayTotal, String? currencySymbol) =>
      dayTotal.abs().formatCurrency(
        currencySymbol,
        roundUp: widget.isRoundUp,
        sign: dayTotal > 0 ? '+' : '−',
      );

  Widget _emptyState(
    BuildContext context,
    AppLocalizations l10n, {
    required bool isFiltered,
  }) => EmptyStateView(
    icon: isFiltered ? Icons.search_off_rounded : Icons.receipt_long_rounded,
    iconBuilder: isFiltered
        ? null
        : (color) => NavIcon(
            kind: NavIconKind.transactions,
            color: color,
            isActive: true,
            size: 34,
          ),
    title: isFiltered ? l10n.emptySearchTitle : l10n.emptyHistoryTitle,
    subtitle: isFiltered ? l10n.emptySearchDesc : l10n.emptyHistoryDesc,
    accentColor: AppColors.primary(context),
    actionLabel: isFiltered ? l10n.resetFilters : l10n.settingTranTitleNew,
    actionIcon: isFiltered ? Icons.filter_alt_off_rounded : null,
    onAction: isFiltered
        ? () => ref.read(homeNotifierProvider.notifier).resetFilters()
        : () => SettingTransaction.setting(context, TransactionType.expense),
  );

  @override
  Widget build(BuildContext context) {
    ref.listen<int?>(homeNotifierProvider.select((s) => s.currentWallet?.id), (
      prev,
      next,
    ) {
      if (prev != next && _scrollController.hasClients) {
        _scrollController.jumpTo(0);
      }
    });

    final periodTransactions = ref.watch(
      homeNotifierProvider.select((s) => s.periodTransactions),
    );
    final isPeriodLoading = ref.watch(
      homeNotifierProvider.select((s) => s.isPeriodLoading),
    );
    final currencySymbol = ref.watch(
      homeNotifierProvider.select((s) => s.currentWallet?.currency?.symbol),
    );
    final fallbackTransactions = ref.watch(
      transactionNotifierProvider.select((s) => s.transactions),
    );
    final isLoading = ref.watch(
      transactionNotifierProvider.select((s) => s.isLoading),
    );

    final searchQuery = ref.watch(
      homeNotifierProvider.select((s) => s.searchQuery),
    );
    final searchResults = ref.watch(
      homeNotifierProvider.select((s) => s.searchResults),
    );
    final isSearchLoading = ref.watch(
      homeNotifierProvider.select((s) => s.isSearchLoading),
    );
    final typeFilter = ref.watch(
      homeNotifierProvider.select((s) => s.typeFilter),
    );
    final isSearchingActive = searchQuery.trim().isNotEmpty;
    final rawTransactions = isSearchingActive && searchResults != null
        ? searchResults
        : (periodTransactions ?? fallbackTransactions);

    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;

    final hasTopHeader = widget.topHeader != null;

    if ((isLoading ||
            isPeriodLoading ||
            (isSearchingActive && isSearchLoading)) &&
        rawTransactions.isEmpty) {
      if (!hasTopHeader) {
        return TransactionsSkeletonList(topPadding: widget.topPadding);
      }
      return ListView(
        controller: _scrollController,
        padding: EdgeInsets.only(
          top: widget.topPadding,
          bottom: widget.bottomPadding,
        ),
        children: [
          widget.topHeader!,
          const SizedBox(height: 12),
          const TransactionsSkeletonList(topPadding: 0, shrinkWrap: true),
        ],
      );
    }

    final transactions = _applyFilters(
      rawTransactions,
      searchQuery,
      typeFilter,
      l10n,
    );
    final isFiltered = searchQuery.trim().isNotEmpty || typeFilter != null;

    if (transactions.isEmpty) {
      return ListView(
        controller: _scrollController,
        padding: EdgeInsets.only(
          top: widget.topPadding,
          bottom: widget.bottomPadding,
        ),
        children: [
          if (hasTopHeader) widget.topHeader!,
          const SizedBox(height: 24),
          _emptyState(context, l10n, isFiltered: isFiltered),
        ],
      );
    }

    final groups = _getGroups(transactions);
    final headerOffset = hasTopHeader ? 1 : 0;

    return ListView.builder(
      controller: _scrollController,
      padding: EdgeInsets.only(
        top: widget.topPadding,
        bottom: widget.bottomPadding,
      ),
      clipBehavior: Clip.none,
      itemCount: groups.length + headerOffset,
      itemBuilder: (_, index) {
        var cursor = index;
        if (hasTopHeader) {
          if (cursor == 0) return widget.topHeader!;
          cursor -= 1;
        }

        final group = groups[cursor];
        final formattedDate = _formatHeaderDate(group.date, l10n, locale);
        final totalText = widget.showAmounts
            ? _formatDayTotal(group.dayTotal, currencySymbol)
            : '••••';
        final dayTotalColor = group.dayTotal > 0
            ? AppColors.incomeOnSurface(context)
            : AppColors.onSurfaceVariant(context);

        return StaggeredFadeIn(
          key: ValueKey(group.date.millisecondsSinceEpoch),
          index: cursor,
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 6, 16, 6),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest(context),
              borderRadius: AppRadius.lgAll,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  container: true,
                  header: true,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          formattedDate,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyle.labelMd(
                            color: AppColors.onSurfaceVariant(context),
                          ),
                        ),
                      ),
                      if (group.transactions.length > 1 &&
                          group.dayTotal != 0) ...[
                        const SizedBox(width: 8),
                        Text(
                          totalText,
                          style: AppTextStyle.monoMd(color: dayTotalColor),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                for (var i = 0; i < group.transactions.length; i++) ...[
                  if (i > 0)
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.outlineVariant(context),
                    ),
                  Semantics(
                    container: true,
                    child: Consumer(
                      builder: (context, ref, child) {
                        final active = ref.watch(
                          highlightProvider.select(
                            (id) => id == group.transactions[i].id,
                          ),
                        );
                        return TweenAnimationBuilder<double>(
                          key: ValueKey((group.transactions[i].id, active)),
                          tween: Tween(begin: active ? 0.24 : 0.0, end: 0),
                          duration: Duration(
                            milliseconds:
                                MediaQuery.disableAnimationsOf(context)
                                ? 0
                                : 1300,
                          ),
                          builder: (context, alpha, child) => ColoredBox(
                            color: AppColors.primary(context)
                                .withValues(alpha: alpha),
                            child: child!,
                          ),
                          child: child,
                        );
                      },
                      child: TransactionItem(
                        key: ValueKey(group.transactions[i].id),
                        transaction: group.transactions[i],
                        isRoundUp: widget.isRoundUp,
                        currencySymbol: currencySymbol,
                        groupedInCard: true,
                        showAmount: widget.showAmounts,
                        onRepeat:
                            widget.showAmounts &&
                                group.transactions[i].transferGroupId == null &&
                                group.transactions[i].category?.id !=
                                    FinanceCategories.transfer.id
                            ? () => _repeatTransaction(group.transactions[i])
                            : null,
                        onDelete: () =>
                            _deleteTransaction(group.transactions[i]),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
