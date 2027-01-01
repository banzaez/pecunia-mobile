import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/loan.dart';
import 'package:pecunia/providers/loan_notifier.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/home/widgets/home_header_button.dart';
import 'package:pecunia/screen/loans/widgets/loan_payment_sheet.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/util/loan_calculator.dart';
import 'package:pecunia/widgets/app_card.dart';
import 'package:pecunia/widgets/custom_app_bar.dart';
import 'package:pecunia/widgets/empty_state_view.dart';
import 'package:pecunia/widgets/nav_icons.dart';
import 'package:pecunia/widgets/floating_bottom_nav.dart';
import 'package:pecunia/widgets/list_edge_fade.dart';
import 'package:pecunia/widgets/provider_error_listener.dart';
import 'package:pecunia/widgets/search_app_bar.dart';
import 'package:pecunia/widgets/skeleton_loader.dart';

part 'widgets/loans_summary_widgets.dart';
part 'widgets/loan_card.dart';

enum _LoanFilter { all, credits, creditCards, debts, closed }

class LoansScreen extends ConsumerStatefulWidget {
  const LoansScreen({super.key, this.showBottomNav = true});

  final bool showBottomNav;

  @override
  ConsumerState<LoansScreen> createState() => _LoansScreenState();
}

class _LoansScreenState extends ConsumerState<LoansScreen> {
  late final AppLifecycleListener _lifecycle;
  _LoanFilter _filter = _LoanFilter.all;
  bool _isSearching = false;
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (mounted) ref.read(loanNotifierProvider.notifier).refreshLoans();
      },
    );
    Future.microtask(() {
      if (mounted) {
        ref.read(loanNotifierProvider.notifier).refreshLoans();
      }
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    AppHaptics.selection();
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) _searchCtrl.clear();
    });
  }

  Future<void> _createLoan() async {
    final saved = await context.push<bool>(AppRoute.loanForm.path);
    if (saved == true && mounted) {
      setState(() => _filter = _LoanFilter.all);
    }
  }

  List<Loan> _applyFilter(List<Loan> loans, _LoanFilter filter) =>
      switch (filter) {
        _LoanFilter.all => loans.where((l) => !l.isClosed).toList(),
        _LoanFilter.credits =>
          loans
              .where(
                (l) =>
                    !l.isClosed &&
                    (l.type == LoanType.annuity ||
                        l.type == LoanType.differentiated),
              )
              .toList(),
        _LoanFilter.creditCards =>
          loans
              .where((l) => !l.isClosed && l.type == LoanType.creditCard)
              .toList(),
        _LoanFilter.debts =>
          loans
              .where((l) => !l.isClosed && l.type == LoanType.personalDebt)
              .toList(),
        _LoanFilter.closed => loans.where((l) => l.isClosed).toList(),
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final loanState = ref.watch(loanNotifierProvider);
    final summary = ref.watch(loansSummaryProvider);
    final settings = ref.watch(settingsNotifierProvider);

    listenProviderError(
      ref,
      context,
      provider: loanNotifierProvider,
      selectError: (s) => (s as LoanState?)?.error,
      clearError: () => ref.read(loanNotifierProvider.notifier).clearError(),
    );

    final mainCurrency = settings.currency ?? Loan.defaultCurrency;
    final activeLoans = loanState.activeLoans;
    final query = _searchCtrl.text.trim().toLowerCase();
    final groups = {
      for (final f in _LoanFilter.values) f: _applyFilter(loanState.loans, f),
    };
    final available = groups.keys.where((f) => groups[f]!.isNotEmpty).toList();
    // A single active type would show exactly the same rows as "All".
    available.removeWhere(
      (f) =>
          f != _LoanFilter.all &&
          f != _LoanFilter.closed &&
          groups[f]!.length == activeLoans.length,
    );
    final selected = available.contains(_filter)
        ? _filter
        : available.firstOrNull ?? _LoanFilter.all;
    final filtered = groups[selected]!.where((loan) {
      if (query.isEmpty) return true;
      return loan.name.toLowerCase().contains(query) ||
          loan.lender.toLowerCase().contains(query) ||
          loan.notes.toLowerCase().contains(query);
    }).toList();
    if (selected != _LoanFilter.closed) {
      final now = DateTime.now();
      final due = {
        for (final loan in filtered) loan.id: loan.daysUntilNextPayment(now),
      };
      filtered.sort((a, b) {
        final byDate = due[a.id]!.compareTo(due[b.id]!);
        return byDate != 0 ? byDate : a.name.compareTo(b.name);
      });
    }
    final nearest = filtered
        .where(
          (l) =>
              !l.isOwedToMe &&
              !l.isClosed &&
              summary.nextPaymentByLoanId.containsKey(l.id) &&
              l.nextPaymentDate() != null,
        )
        .firstOrNull;
    final featured = selected == _LoanFilter.all && query.isEmpty
        ? nearest
        : null;
    if (featured != null) {
      filtered.remove(featured);
      filtered.insert(0, featured);
    }
    final systemBottom = MediaQuery.paddingOf(context).bottom;
    final primary = AppColors.primary(context);

    return Scaffold(
      appBar: _isSearching
          ? SearchAppBar(
              controller: _searchCtrl,
              hintText: l10n.searchLoansHint,
              onChanged: (_) => setState(() {}),
              onClose: _toggleSearch,
            )
          : CustomAppBar(
              title: l10n.loansTitle,
              showBackButton: false,
              actions: [
                HomeHeaderButton(
                  icon: Icons.search_rounded,
                  tooltip: l10n.searchLoansHint,
                  onPressed: _toggleSearch,
                ),
              ],
            ),
      body: Stack(
        children: [
          if (!loanState.hasLoaded && loanState.isLoading)
            ListView(
              padding: EdgeInsets.fromLTRB(16, 12, 16, systemBottom + 110),
              children: const [
                SkeletonBox(height: 148, borderRadius: AppRadius.lg),
                SizedBox(height: 14),
                SkeletonBox(height: 36, borderRadius: AppRadius.full),
                SizedBox(height: 12),
                SkeletonBox(height: 132, borderRadius: AppRadius.lg),
                SizedBox(height: 10),
                SkeletonBox(height: 132, borderRadius: AppRadius.lg),
              ],
            )
          else if (loanState.loans.isEmpty && loanState.hasLoaded)
            Padding(
              padding: EdgeInsets.only(bottom: systemBottom + 88),
              child: EmptyStateView(
                icon: Icons.account_balance_outlined,
                iconBuilder: (color) => NavIcon(
                  kind: NavIconKind.loans,
                  color: color,
                  isActive: true,
                  size: 34,
                ),
                actionLabel: l10n.loanFormNewTitle,
                onAction: _createLoan,
                title: l10n.loansEmptyTitle,
                subtitle: l10n.loansEmptySubtitle,
                accentColor: primary,
              ),
            )
          else
            RefreshIndicator(
              onRefresh: () =>
                  ref.read(loanNotifierProvider.notifier).refreshLoans(),
              child: ListView(
                padding: EdgeInsets.fromLTRB(0, 12, 0, systemBottom + 110),
                children: [
                  if (selected == _LoanFilter.all && query.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: _LoansSummaryCard(
                        totalDebt: summary.totalDebt,
                        totalMonthly: summary.totalMonthly,
                        totalOwedToMe: summary.totalOwedToMe,
                        currencySymbol: mainCurrency.symbol,
                        roundUp: settings.isRoundUp,
                      ),
                    ),
                  if (available.length > 1)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 4,
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<_LoanFilter>(
                          isExpanded: true,
                          icon: const Icon(Icons.expand_more_rounded),
                          value: selected,
                          items: [
                            for (final f in available)
                              DropdownMenuItem(
                                value: f,
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.filter_list_rounded,
                                      size: 19,
                                      color: AppColors.onSurfaceVariant(
                                        context,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        _filterPillLabel(
                                          l10n,
                                          f,
                                          groups[f]!.length,
                                        ),
                                        style: AppTextStyle.labelMd(
                                          color: AppColors.onSurface(context),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                          onChanged: (f) {
                            if (f != null) {
                              AppHaptics.selection();
                              setState(() => _filter = f);
                            }
                          },
                        ),
                      ),
                    )
                  else if (selected == _LoanFilter.all && query.isEmpty)
                    const SizedBox(height: 12),
                  if (filtered.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 32,
                      ),
                      child: Center(
                        child: Text(
                          query.isNotEmpty
                              ? l10n.searchNothingFound
                              : l10n.loansEmptyFiltered,
                          style: AppTextStyle.bodyMd(
                            color: AppColors.onSurfaceVariant(context),
                          ),
                        ),
                      ),
                    )
                  else
                    for (final loan in filtered) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: _LoanCard(
                          loan: loan,
                          featured: loan == featured,
                          nextAmount:
                              summary.nextPaymentByLoanId[loan.id] ?? 0.0,
                          roundUp: settings.isRoundUp,
                          onTap: () => context.push('/loans/${loan.id}'),
                          onQuickPay:
                              loan.isClosed ||
                                  loan.remainingPrincipal <= 0 ||
                                  !summary.nextPaymentByLoanId.containsKey(
                                    loan.id,
                                  )
                              ? null
                              : () => showLoanPaymentSheet(context, loan: loan),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                ],
              ),
            ),
          const Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 112,
            child: ListEdgeFade(height: 112, forBottomNav: true),
          ),
          if (widget.showBottomNav)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: FloatingBottomNav(
                activeTab: FloatingNavTab.loans,
                onPrimaryAction: _createLoan,
              ),
            ),
        ],
      ),
    );
  }

  String _filterPillLabel(
    AppLocalizations l10n,
    _LoanFilter filter,
    int count,
  ) {
    final base = switch (filter) {
      _LoanFilter.all => l10n.loanFilterAll,
      _LoanFilter.credits => l10n.loanFilterCredits,
      _LoanFilter.creditCards => l10n.loanFilterCreditCards,
      _LoanFilter.debts => l10n.loanFilterDebts,
      _LoanFilter.closed => l10n.loanFilterClosed,
    };
    return count > 0 ? '$base · $count' : base;
  }
}
