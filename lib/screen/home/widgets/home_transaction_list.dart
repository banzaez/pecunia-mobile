import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/screen/home/home_controller.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/widgets/empty_state_view.dart';
import 'package:pecunia/widgets/staggered_fade_in.dart';
import 'package:pecunia/widgets/transaction_item.dart';

sealed class HomeListItem {}

class DateHeaderItem extends HomeListItem {
  final DateTime date;
  final double dayTotal;

  DateHeaderItem(this.date, this.dayTotal);
}

class TransactionItemWrapper extends HomeListItem {
  final Transaction transaction;

  TransactionItemWrapper(this.transaction);
}

class HomeTransactionList extends ConsumerStatefulWidget {
  const HomeTransactionList({
    super.key,
    required this.isRoundUp,
    required this.topPadding,
    required this.bottomPadding,
  });

  final bool isRoundUp;
  final double topPadding;
  final double bottomPadding;

  @override
  ConsumerState<HomeTransactionList> createState() =>
      _HomeTransactionListState();
}

class _HomeTransactionListState extends ConsumerState<HomeTransactionList> {
  final _scrollController = ScrollController();
  List<Transaction>? _cachedTransactions;
  List<HomeListItem> _cachedListItems = const [];

  List<HomeListItem> _getListItems(List<Transaction> transactions) {
    if (identical(_cachedTransactions, transactions)) {
      return _cachedListItems;
    }
    _cachedTransactions = transactions;
    _cachedListItems = _buildHomeList(transactions);
    return _cachedListItems;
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
      ref.read(transactionNotifierProvider.notifier).loadMore();
    }
  }

  Future<bool> _deleteTransaction(int id) async {
    await ref.read(transactionNotifierProvider.notifier).deleteSQL(id);
    return ref.read(transactionNotifierProvider).error == null;
  }

  List<HomeListItem> _buildHomeList(List<Transaction> transactions) {
    final list = <HomeListItem>[];
    if (transactions.isEmpty) return list;

    DateTime? currentDay;
    final dayTransactions = <Transaction>[];

    void addCurrentGroup() {
      if (dayTransactions.isEmpty || currentDay == null) return;
      final dayTotal = dayTransactions.fold<double>(
        0,
        (sum, t) => sum + t.amount,
      );
      list.add(DateHeaderItem(currentDay, dayTotal));
      for (final t in dayTransactions) {
        list.add(TransactionItemWrapper(t));
      }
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

    return list;
  }

  String _formatHeaderDate(
    DateTime date,
    AppLocalizations l10n,
    String locale,
  ) {
    if (date.isToday) {
      return l10n.dateToday;
    }
    if (date.isYesterday) {
      return l10n.dateYesterday;
    }

    final pattern = switch (locale) {
      'ru' => 'd MMMM, EEEE',
      'uk' => 'd MMMM, EEEE',
      'pl' => 'd MMMM, EEEE',
      'es' => 'd MMMM, EEEE',
      'fr' => 'd MMMM, EEEE',
      _ => 'EEEE, MMMM d',
    };
    try {
      final formatted = date.toFormat(pattern, locale: locale);
      if (formatted.isNotEmpty) {
        return formatted[0].toUpperCase() + formatted.substring(1);
      }
      return formatted;
    } catch (_) {
      return date.formatDDMMSYYYY;
    }
  }

  String _formatDayTotal(double dayTotal, String? currencySymbol) {
    final absFormatted = dayTotal.abs().formatSumCustom(
      roundUp: widget.isRoundUp,
    );
    final sign = dayTotal > 0 ? '+ ' : '- ';
    final sym = currencySymbol;
    if (sym == null || sym.isEmpty) return '$sign$absFormatted';
    if (sym == '\$' || sym == '€' || sym == '£') {
      return '$sign$sym$absFormatted';
    }
    return '$sign$absFormatted $sym';
  }

  Widget _dateHeaderWidget(
    BuildContext context,
    DateTime date,
    double dayTotal,
    AppLocalizations l10n,
    String locale,
    bool isDark,
    String? currencySymbol,
  ) {
    final formattedDate = _formatHeaderDate(date, l10n, locale);
    final totalText = _formatDayTotal(dayTotal, currencySymbol);
    final accentColor = dayTotal > 0
        ? AppColors.incomeOnSurface(context)
        : dayTotal < 0
        ? AppColors.expenseAccent(context)
        : AppColors.neutralMuted(context);
    final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);

    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                formattedDate,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle.text15w600(color: titleColor),
              ),
            ),
            if (dayTotal != 0) ...[
              const SizedBox(width: 8),
              Text(
                totalText,
                style: AppTextStyle.text14w600(color: accentColor),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _emptyState(BuildContext context, AppLocalizations l10n) =>
      EmptyStateView(
        icon: Icons.receipt_long_rounded,
        title: l10n.emptyHistoryTitle,
        subtitle: l10n.emptyHistoryDesc,
        accentColor: AppColors.brandAccent(context),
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

    final transactions = periodTransactions ?? fallbackTransactions;

    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if ((isLoading || isPeriodLoading) && transactions.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (transactions.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(
          top: widget.topPadding,
          bottom: widget.bottomPadding,
        ),
        child: _emptyState(context, l10n),
      );
    }

    final listItems = _getListItems(transactions);

    return ListView.builder(
      controller: _scrollController,
      padding: EdgeInsets.only(
        top: widget.topPadding,
        bottom: widget.bottomPadding,
      ),
      clipBehavior: Clip.none,
      itemCount: listItems.length,
      itemBuilder: (_, index) {
        final item = listItems[index];

        if (item is DateHeaderItem) {
          return _dateHeaderWidget(
            context,
            item.date,
            item.dayTotal,
            l10n,
            locale,
            isDark,
            currencySymbol,
          );
        } else if (item is TransactionItemWrapper) {
          final transaction = item.transaction;
          return StaggeredFadeIn(
            key: ValueKey(transaction.id),
            index: index,
            child: TransactionItem(
              key: ValueKey(transaction.id),
              transaction: transaction,
              isRoundUp: widget.isRoundUp,
              currencySymbol: currencySymbol,
              onDelete: () => _deleteTransaction(transaction.id),
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
