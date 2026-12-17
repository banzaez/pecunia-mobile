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

enum _LoanFilter { all, credits, creditCards, debts, closed }

class LoansScreen extends ConsumerStatefulWidget {
  const LoansScreen({super.key, this.showBottomNav = true});

  final bool showBottomNav;

  @override
  ConsumerState<LoansScreen> createState() => _LoansScreenState();
}

class _LoansScreenState extends ConsumerState<LoansScreen> {
  _LoanFilter _filter = _LoanFilter.all;
  bool _isSearching = false;
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        ref.read(loanNotifierProvider.notifier).refreshLoans();
      }
    });
  }

  @override
  void dispose() {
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
    final filtered = _applyFilter(loanState.loans, _filter).where((loan) {
      if (query.isEmpty) return true;
      return loan.name.toLowerCase().contains(query) ||
          loan.lender.toLowerCase().contains(query) ||
          loan.notes.toLowerCase().contains(query);
    }).toList();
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
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _LoansSummaryCard(
                      totalDebt: summary.totalDebt,
                      totalMonthly: summary.totalMonthly,
                      totalOwedToMe: summary.totalOwedToMe,
                      currencySymbol: mainCurrency.symbol,
                      roundUp: settings.isRoundUp,
                      activeCount: activeLoans.length,
                    ),
                  ),
                  if (summary.upcomingLoans.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: _UpcomingPaymentBanner(
                        loan: summary.upcomingLoans.first,
                        upcomingCount: summary.upcomingLoans.length,
                        nextAmount:
                            summary.nextPaymentByLoanId[summary
                                .upcomingLoans
                                .first
                                .id] ??
                            0.0,
                        roundUp: settings.isRoundUp,
                        onTap: () => context.push(
                          '/loans/${summary.upcomingLoans.first.id}',
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        for (final (idx, f) in _LoanFilter.values.indexed) ...[
                          _FilterPill(
                            label: _filterPillLabel(
                              l10n,
                              f,
                              _applyFilter(loanState.loans, f).length,
                            ),
                            isSelected: _filter == f,
                            onTap: () {
                              AppHaptics.selection();
                              setState(() => _filter = f);
                            },
                          ),
                          if (idx < _LoanFilter.values.length - 1)
                            const SizedBox(width: 8),
                        ],
                      ],
                    ),
                  ),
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
                          nextAmount:
                              summary.nextPaymentByLoanId[loan.id] ?? 0.0,
                          roundUp: settings.isRoundUp,
                          onTap: () => context.push('/loans/${loan.id}'),
                          onQuickPay:
                              loan.isClosed || loan.remainingPrincipal <= 0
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

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bgColor = isSelected
        ? AppColors.inverseSurface(context)
        : AppColors.surfaceContainerLowest(context);
    final fgColor = isSelected
        ? AppColors.inverseOnSurface(context)
        : AppColors.onSurfaceVariant(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppRadius.fullAll,
        border: Border.all(
          color: isSelected ? bgColor : AppColors.outlineVariant(context),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.fullAll,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: TweenAnimationBuilder<Color?>(
              tween: ColorTween(end: fgColor),
              duration: const Duration(milliseconds: 140),
              curve: Curves.easeOut,
              builder: (context, animatedFg, _) => Text(
                label,
                maxLines: 1,
                style: AppTextStyle.labelMd(color: animatedFg ?? fgColor),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoansSummaryCard extends StatelessWidget {
  const _LoansSummaryCard({
    required this.totalDebt,
    required this.totalMonthly,
    required this.totalOwedToMe,
    required this.currencySymbol,
    required this.roundUp,
    required this.activeCount,
  });

  final double totalDebt;
  final double totalMonthly;
  final double totalOwedToMe;
  final String currencySymbol;
  final bool roundUp;
  final int activeCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface = AppColors.onSurface(context);
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);
    final outlineVariant = AppColors.outlineVariant(context);
    final incomeColor = AppColors.incomeOnSurface(context);
    final expenseColor = AppColors.expenseAccent(context);

    final onlyOwedToMe = totalDebt <= 0 && totalOwedToMe > 0;
    final heroLabel = onlyOwedToMe ? l10n.loanOwedToMe : l10n.loansTotalDebt;
    final heroValue = onlyOwedToMe ? totalOwedToMe : totalDebt;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest(context),
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: outlineVariant),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                heroLabel,
                style: AppTextStyle.bodySm(color: onSurfaceVariant),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer(context),
                  borderRadius: AppRadius.fullAll,
                ),
                child: Text(
                  l10n.loansActiveCount(activeCount),
                  style: AppTextStyle.labelSm(color: onSurfaceVariant),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              heroValue.formatCurrency(currencySymbol, roundUp: roundUp),
              style: AppTextStyle.displayLgMobile(
                color: onlyOwedToMe ? incomeColor : onSurface,
              ),
            ),
          ),
          if (totalMonthly > 0 || (!onlyOwedToMe && totalOwedToMe > 0)) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: outlineVariant)),
              ),
              child: Row(
                children: [
                  if (totalMonthly > 0)
                    Expanded(
                      child: _SummaryMetric(
                        icon: Icons.calendar_month_rounded,
                        iconBg: AppColors.expenseContainerColor(context),
                        iconColor: AppColors.onExpenseContainerColor(context),
                        label: l10n.loanMonthlyPayment,
                        value: totalMonthly.formatCurrency(
                          currencySymbol,
                          roundUp: roundUp,
                        ),
                        valueColor: expenseColor,
                      ),
                    ),
                  if (totalMonthly > 0 && !onlyOwedToMe && totalOwedToMe > 0)
                    const SizedBox(width: 12),
                  if (!onlyOwedToMe && totalOwedToMe > 0)
                    Expanded(
                      child: _SummaryMetric(
                        icon: Icons.south_west_rounded,
                        iconBg: AppColors.incomeContainerColor(context),
                        iconColor: AppColors.onIncomeContainerColor(context),
                        label: l10n.loanOwedToMe,
                        value: totalOwedToMe.formatCurrency(
                          currencySymbol,
                          roundUp: roundUp,
                        ),
                        valueColor: incomeColor,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
          child: Icon(icon, size: 16, color: iconColor),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle.bodySm(
                  color: AppColors.onSurfaceVariant(context),
                ),
              ),
              const SizedBox(height: 1),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  maxLines: 1,
                  style: AppTextStyle.monoMd(color: valueColor),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _UpcomingPaymentBanner extends StatelessWidget {
  const _UpcomingPaymentBanner({
    required this.loan,
    required this.upcomingCount,
    required this.nextAmount,
    required this.roundUp,
    required this.onTap,
  });

  final Loan loan;
  final int upcomingCount;
  final double nextAmount;
  final bool roundUp;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final days = loan.daysUntilNextPayment();
    final isOverdue = days < 0;

    final accent = isOverdue
        ? AppColors.errorOnSurface(context)
        : AppColors.onExpenseContainerColor(context);
    final bgColor = isOverdue
        ? AppColors.errorContainer(context)
        : AppColors.expenseContainerColor(context);
    final borderColor = isOverdue
        ? AppColors.errorOnSurface(context).withValues(alpha: 0.35)
        : AppColors.expenseAccent(context).withValues(alpha: 0.25);

    final subtitle = isOverdue
        ? l10n.loanOverdueDays(days.abs())
        : (days == 0 ? l10n.loanDueToday : l10n.loanDueInDays(days));

    return AppCard(
      color: bgColor,
      borderColor: borderColor,
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isOverdue
                        ? Icons.warning_amber_rounded
                        : Icons.notifications_active_rounded,
                    color: accent,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.loanUpcomingPayment(loan.name),
                              style: AppTextStyle.titleMd(
                                color: AppColors.onSurface(context),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (upcomingCount > 1) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.14),
                                borderRadius: AppRadius.fullAll,
                              ),
                              child: Text(
                                '+${upcomingCount - 1}',
                                style: AppTextStyle.labelSm(color: accent),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(subtitle, style: AppTextStyle.bodySm(color: accent)),
                    ],
                  ),
                ),
                if (nextAmount > 0) ...[
                  const SizedBox(width: 8),
                  Text(
                    nextAmount.formatCurrency(
                      loan.currency.symbol,
                      roundUp: roundUp,
                    ),
                    style: AppTextStyle.monoTitleMd(color: accent),
                  ),
                ],
                const SizedBox(width: 4),
                Icon(Icons.chevron_right_rounded, size: 18, color: accent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LoanCard extends StatelessWidget {
  const _LoanCard({
    required this.loan,
    required this.nextAmount,
    required this.roundUp,
    required this.onTap,
    this.onQuickPay,
  });

  final Loan loan;
  final double nextAmount;
  final bool roundUp;
  final VoidCallback onTap;
  final VoidCallback? onQuickPay;

  IconData _iconFor(LoanType type) => switch (type) {
    LoanType.annuity ||
    LoanType.differentiated => Icons.account_balance_rounded,
    LoanType.creditCard => Icons.credit_card_rounded,
    LoanType.personalDebt => Icons.handshake_rounded,
  };

  (Color bg, Color fg) _iconColors(BuildContext context) {
    if (loan.isClosed) {
      return (
        AppColors.surfaceContainer(context),
        AppColors.onSurfaceVariant(context),
      );
    }
    return switch (loan.type) {
      LoanType.annuity || LoanType.differentiated => (
        AppColors.expenseContainerColor(context),
        AppColors.onExpenseContainerColor(context),
      ),
      LoanType.creditCard => (
        AppColors.tertiary(context).withValues(alpha: 0.12),
        AppColors.tertiary(context),
      ),
      LoanType.personalDebt =>
        loan.isOwedToMe
            ? (
                AppColors.incomeContainerColor(context),
                AppColors.onIncomeContainerColor(context),
              )
            : (
                AppColors.warningColor(context).withValues(alpha: 0.14),
                AppColors.warningColor(context),
              ),
    };
  }

  String _typeBadge(AppLocalizations l10n) => switch (loan.type) {
    LoanType.annuity || LoanType.differentiated => l10n.loanCategoryCredit,
    LoanType.creditCard => l10n.loanTypeCreditCard,
    LoanType.personalDebt =>
      loan.isOwedToMe ? l10n.loanOwedToMe : l10n.loanIOwe,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final primary = AppColors.primary(context);
    final onSurface = AppColors.onSurface(context);
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);
    final outlineVariant = AppColors.outlineVariant(context);
    final sym = loan.currency.symbol;
    final nextDate = loan.nextPaymentDate();
    final days = loan.daysUntilNextPayment();
    final pct = (loan.progress * 100).round();
    final (iconBg, iconFg) = _iconColors(context);

    final progressColor = loan.isClosed
        ? AppColors.incomeOnSurface(context)
        : (loan.isOwedToMe ? AppColors.incomeOnSurface(context) : primary);

    final secondaryBalance = loan.type == LoanType.creditCard
        ? '${l10n.loanAvailableCredit}: ${loan.availableCredit.formatCurrency(sym, roundUp: roundUp)}'
        : (loan.principalAmount > 0 &&
                  (loan.principalAmount - loan.remainingPrincipal).abs() > 0.01
              ? '/ ${loan.principalAmount.formatCurrency(sym, roundUp: roundUp)}'
              : null);

    return AppCard(
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: iconBg,
                        borderRadius: AppRadius.mdAll,
                      ),
                      child: Icon(_iconFor(loan.type), color: iconFg, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            loan.name,
                            style: AppTextStyle.titleMd(color: onSurface),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            [
                              _typeBadge(l10n),
                              if (loan.lender.isNotEmpty &&
                                  loan.lender != loan.name)
                                loan.lender,
                              if (loan.interestRate > 0)
                                '${LoanCalculator.formatInterestRate(loan.interestRate)}%',
                            ].join(' · '),
                            style: AppTextStyle.bodySm(color: onSurfaceVariant),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          loan.remainingPrincipal.formatCurrency(
                            sym,
                            roundUp: roundUp,
                          ),
                          style: AppTextStyle.monoTitleMd(
                            color: loan.isOwedToMe
                                ? AppColors.incomeOnSurface(context)
                                : onSurface,
                          ),
                        ),
                        if (secondaryBalance != null)
                          Text(
                            secondaryBalance,
                            style: AppTextStyle.bodySm(color: onSurfaceVariant),
                          ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: AppRadius.fullAll,
                  child: LinearProgressIndicator(
                    value: loan.progress,
                    minHeight: 6,
                    semanticsLabel: loan.name,
                    semanticsValue: '$pct%',
                    backgroundColor: AppColors.surfaceContainer(context),
                    color: progressColor,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      loan.isClosed
                          ? l10n.loanClosedBadge
                          : '${l10n.loanPaidLabel} ${loan.paidPrincipal.formatCurrency(sym, roundUp: roundUp)}',
                      style: AppTextStyle.bodySm(color: onSurfaceVariant),
                    ),
                    Text(
                      '$pct%',
                      style: AppTextStyle.monoSm(color: onSurfaceVariant),
                    ),
                  ],
                ),
                if (!loan.isClosed &&
                    (nextDate != null || onQuickPay != null)) ...[
                  const SizedBox(height: 10),
                  Divider(height: 1, thickness: 1, color: outlineVariant),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (nextDate != null)
                        Expanded(
                          child: Row(
                            children: [
                              Icon(
                                Icons.event_outlined,
                                size: 15,
                                color: days <= 0
                                    ? AppColors.errorOnSurface(context)
                                    : onSurfaceVariant,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  nextAmount > 0
                                      ? '${nextDate.formatDDMMM} · ${nextAmount.formatCurrency(sym, roundUp: roundUp)}'
                                      : nextDate.formatDDMMM,
                                  style: AppTextStyle.bodySm(
                                    color: days < 0
                                        ? AppColors.errorOnSurface(context)
                                        : onSurfaceVariant,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (!loan.isOwedToMe && days <= 5) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: days < 0
                                        ? AppColors.errorContainer(context)
                                        : AppColors.expenseContainerColor(
                                            context,
                                          ),
                                    borderRadius: AppRadius.fullAll,
                                  ),
                                  child: Text(
                                    days < 0
                                        ? l10n.loanOverdueDays(days.abs())
                                        : (days == 0
                                              ? l10n.loanDueToday
                                              : l10n.loanDueInDays(days)),
                                    style: AppTextStyle.labelSm(
                                      color: days < 0
                                          ? AppColors.errorOnSurface(context)
                                          : AppColors.onExpenseContainerColor(
                                              context,
                                            ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        )
                      else
                        const Spacer(),
                      if (onQuickPay != null) ...[
                        const SizedBox(width: 8),
                        Material(
                          color: loan.isOwedToMe
                              ? AppColors.incomeContainerColor(context)
                              : AppColors.expenseContainerColor(context),
                          borderRadius: AppRadius.fullAll,
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: onQuickPay,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.payments_outlined,
                                    size: 15,
                                    color: loan.isOwedToMe
                                        ? AppColors.onIncomeContainerColor(
                                            context,
                                          )
                                        : AppColors.onExpenseContainerColor(
                                            context,
                                          ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    loan.isOwedToMe
                                        ? l10n.loanReceiveAction
                                        : l10n.loanPayAction,
                                    style: AppTextStyle.labelMd(
                                      color: loan.isOwedToMe
                                          ? AppColors.onIncomeContainerColor(
                                              context,
                                            )
                                          : AppColors.onExpenseContainerColor(
                                              context,
                                            ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
