import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/providers/category_notifier.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/screen/transactions/transactions_arguments.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/util/category_icon_helper.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/util/transaction_undo_helper.dart';
import 'package:pecunia/widgets/custom_app_bar.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/widgets/empty_state_view.dart';
import 'package:pecunia/widgets/nav_icons.dart';
import 'package:pecunia/widgets/skeleton_loader.dart';
import 'package:pecunia/widgets/staggered_fade_in.dart';
import 'package:pecunia/widgets/transaction_item.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key, required this.args});

  final TransactionsArguments args;

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  bool _isLoading = true;
  String? _loadError;
  List<Transaction> _transactions = [];
  int _loadGeneration = 0;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadTransactions();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text;
    });
  }

  Future<void> _loadTransactions() async {
    final gen = ++_loadGeneration;
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final list = await ref
          .read(transactionNotifierProvider.notifier)
          .selectByWalletIdAndCategoryAndByPeriod(
            widget.args.walletId,
            widget.args.categoryId,
            widget.args.startDate,
            widget.args.endDate,
            filter: widget.args.filter,
          );
      if (mounted && gen == _loadGeneration) {
        setState(() {
          _transactions = list;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted && gen == _loadGeneration) {
        setState(() {
          _isLoading = false;
          _loadError = e.toString();
        });
      }
    }
  }

  Future<bool> _deleteTransaction(Transaction transaction) async {
    final rows = await deleteTransactionWithUndo(context, ref, transaction.id);
    if (rows.isNotEmpty && mounted) {
      final ids = rows.map((t) => t.id).toSet();
      setState(() => _transactions.removeWhere((t) => ids.contains(t.id)));
    }
    return rows.isNotEmpty;
  }

  List<Transaction> _getFilteredTransactions(AppLocalizations l10n) {
    if (_searchQuery.trim().isEmpty) {
      return _transactions;
    }
    final query = _searchQuery.toLowerCase().trim();
    return _transactions.where((t) {
      final categoryName = t.category?.localizedName(l10n).toLowerCase() ?? '';
      final subcategoryName =
          t.subcategory?.localizedName(l10n).toLowerCase() ?? '';
      final desc = t.description.toLowerCase();
      final amount = t.amount.toString();
      final amountFormatted = t.amount.abs().toString();

      return categoryName.contains(query) ||
          subcategoryName.contains(query) ||
          desc.contains(query) ||
          amount.contains(query) ||
          amountFormatted.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(transactionNotifierProvider.select((s) => s.revision), (
      prev,
      next,
    ) {
      if (prev != null && prev != next && mounted) {
        _loadTransactions();
      }
    });

    final l10n = AppLocalizations.of(context);
    final isRoundUp = ref.watch(
      settingsNotifierProvider.select((s) => s.isRoundUp),
    );
    final category = ref
        .watch(categoryNotifierProvider)
        .findById(widget.args.categoryId);
    final catTitle = category?.localizedName(l10n) ?? l10n.transactionsTitle;
    final periodSubtitle = formatDateRange(
      widget.args.startDate,
      widget.args.endDate,
      Localizations.localeOf(context).toString(),
    );
    return Scaffold(
      appBar: CustomAppBar(title: catTitle, subtitle: periodSubtitle),
      body: _list(isRoundUp, l10n),
    );
  }

  Widget _list(bool isRoundUp, AppLocalizations l10n) {
    if (_isLoading) {
      return const TransactionsSkeletonList();
    }

    if (_loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _loadError!,
                style: AppTextStyle.bodyMd(),
                textAlign: TextAlign.center,
              ),
              AppSpaces.v16,
              ElevatedButton(
                onPressed: _loadTransactions,
                child: Text(l10n.startupErrorRetry),
              ),
            ],
          ),
        ),
      );
    }

    if (_transactions.isEmpty) {
      return _emptyState(l10n, isSearchEmpty: false);
    }

    final filtered = _getFilteredTransactions(l10n);
    final category = ref
        .watch(categoryNotifierProvider)
        .findById(widget.args.categoryId);

    // Вычисляем суммарную информацию по отфильтрованным транзакциям
    final totalAmount = filtered.fold<double>(
      0,
      (sum, item) => sum + item.amount,
    );
    final isIncome = totalAmount != 0
        ? totalAmount > 0
        : FinanceCategories.isIncomeCategory(category);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface = AppColors.onSurface(context);
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);

    final accentColor = isIncome
        ? AppColors.incomeOnSurface(context)
        : AppColors.expenseAccent(context);
    final iconBg = isIncome
        ? AppColors.incomeContainerColor(context)
        : AppColors.expenseContainerColor(context);
    final iconFg = isIncome
        ? AppColors.onIncomeContainerColor(context)
        : AppColors.onExpenseContainerColor(context);

    return Column(
      children: [
        // 1. Summary Card
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest(context),
              borderRadius: AppRadius.lgAll,
              border: Border.all(color: AppColors.outlineVariant(context)),
              boxShadow: isDark
                  ? null
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: AppRadius.mdAll,
                  ),
                  child: Icon(
                    CategoryIconHelper.getCategoryIcon(category),
                    color: iconFg,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category?.localizedName(l10n) ?? l10n.transactionsTitle,
                        style: AppTextStyle.titleLg(color: onSurface),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.transactionsCount(filtered.length),
                        style: AppTextStyle.bodySm(
                          color: onSurfaceVariant,
                        ).copyWith(fontFeatures: AppTextStyle.tabularFigures),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      l10n.totalForPeriod,
                      style: AppTextStyle.bodySm(color: onSurfaceVariant),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      (totalAmount > 0 ? '+' : '−') +
                          totalAmount.abs().formatSumCustom(roundUp: isRoundUp),
                      style: AppTextStyle.headlineMd(color: accentColor),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        // 2. Search Input Field (rounded-full)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest(context),
              borderRadius: AppRadius.fullAll,
              border: Border.all(color: AppColors.outlineVariant(context)),
            ),
            child: Row(
              children: [
                Icon(Icons.search_rounded, color: onSurfaceVariant, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    style: AppTextStyle.bodyMd(color: onSurface),
                    decoration: InputDecoration(
                      hintText: l10n.searchPlaceholder,
                      hintStyle: AppTextStyle.bodyMd(color: onSurfaceVariant),
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                if (_searchQuery.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.clear_rounded, size: 18),
                    tooltip: l10n.searchClear,
                    color: onSurfaceVariant,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 28,
                      minHeight: 28,
                    ),
                    onPressed: () => _searchController.clear(),
                  ),
              ],
            ),
          ),
        ),

        // 3. Transactions List in a single Crisp Bento card
        Expanded(
          child: filtered.isEmpty
              ? _emptyState(l10n, isSearchEmpty: true)
              : ListView(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    0,
                    16,
                    16.0 + MediaQuery.paddingOf(context).bottom,
                  ),
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLowest(context),
                        borderRadius: AppRadius.lgAll,
                        border: Border.all(
                          color: AppColors.outlineVariant(context),
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < filtered.length; i++) ...[
                            if (i > 0)
                              Divider(
                                height: 1,
                                thickness: 1,
                                color: AppColors.outlineVariant(context),
                              ),
                            StaggeredFadeIn(
                              key: ValueKey(filtered[i].id),
                              index: i,
                              child: TransactionItem(
                                key: ValueKey(filtered[i].id),
                                transaction: filtered[i],
                                isRoundUp: isRoundUp,
                                groupedInCard: true,
                                showCategoryIcon: false,
                                showDeleteButton: true,
                                onDelete: () => _deleteTransaction(filtered[i]),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _emptyState(
    AppLocalizations l10n, {
    required bool isSearchEmpty,
  }) => EmptyStateView(
    icon: isSearchEmpty ? Icons.search_off_rounded : Icons.receipt_long_rounded,
    iconBuilder: isSearchEmpty
        ? null
        : (color) => NavIcon(
            kind: NavIconKind.transactions,
            color: color,
            isActive: true,
            size: 34,
          ),
    title: isSearchEmpty ? l10n.emptySearchTitle : l10n.emptyTransactionsTitle,
    subtitle: isSearchEmpty ? l10n.emptySearchDesc : l10n.emptyTransactionsDesc,
    accentColor: isSearchEmpty
        ? AppColors.onSurfaceVariant(context)
        : AppColors.primary(context),
  );
}
