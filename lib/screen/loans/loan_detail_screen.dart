import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/util/app_snackbars.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/loan.dart';
import 'package:pecunia/models/loan_payment.dart';
import 'package:pecunia/providers/loan_notifier.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/home/widgets/home_header_button.dart';
import 'package:pecunia/screen/loans/widgets/loan_payment_sheet.dart';
import 'package:pecunia/screen/loans/widgets/loan_segmented_control.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/util/loan_calculator.dart';
import 'package:pecunia/widgets/app_card.dart';
import 'package:pecunia/widgets/custom_app_bar.dart';
import 'package:pecunia/widgets/dialogs/confirm_delete_dialog.dart';
import 'package:pecunia/widgets/empty_state_view.dart';
import 'package:pecunia/widgets/nav_icons.dart';
import 'package:pecunia/widgets/provider_error_listener.dart';

class LoanDetailScreen extends ConsumerStatefulWidget {
  const LoanDetailScreen({
    super.key,
    required this.loanId,
    this.showHistory = false,
  });
  final bool showHistory;

  final int loanId;

  @override
  ConsumerState<LoanDetailScreen> createState() => _LoanDetailScreenState();
}

class _LoanDetailScreenState extends ConsumerState<LoanDetailScreen> {
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    if (widget.showHistory) _tabIndex = 1;
    Future.microtask(() {
      if (!mounted) return;
      final notifier = ref.read(loanNotifierProvider.notifier);
      if (!ref.read(loanNotifierProvider).hasLoaded) {
        notifier.refreshLoans();
      }
      notifier.loadPayments(widget.loanId);
    });
  }

  Future<void> _editLoan(Loan loan) async {
    await context.push<bool>(AppRoute.loanForm.path, extra: loan);
  }

  Future<void> _deleteLoan(Loan loan) async {
    final confirmed = await showConfirmDeleteDialog(context);
    if (!confirmed || !mounted) return;
    final ok = await ref
        .read(loanNotifierProvider.notifier)
        .deleteLoan(
          loan.id,
          registerUndo: prepareUndoNotice(
            context,
            '${AppLocalizations.of(context).undoDeleted} · ${loan.name}',
            bottomMargin: 100,
          ),
        );
    if (ok && mounted) {
      context.pop();
    }
  }

  Future<void> _deletePayment(Loan loan, LoanPayment payment) async {
    final l = AppLocalizations.of(context);
    final wallet = ref
        .read(walletNotifierProvider)
        .wallets
        .where((w) => w.id == payment.walletId)
        .firstOrNull;
    final sql = ref.read(sqlProviderProvider);
    final tx = payment.transactionId == null
        ? null
        : await sql.transactions.selectById(payment.transactionId!);
    final legacy =
        payment.strategy == EarlyRepaymentStrategy.reduceTerm &&
        await sql.loans.needsTermReview(payment.id);
    if (!mounted) return;
    final confirmed = await showConfirmDialog(
      context,
      title: l.dialogDeleteTitle,
      content: [
        '${loan.name} · ${payment.totalAmount.formatCurrency(loan.currency.symbol)}',
        '${l.loanFieldRemaining} +${payment.principalPart.formatCurrency(loan.currency.symbol)}',
        if (tx != null)
          '${l.dialogDeleteDelete} · ${wallet?.name ?? l.walletsTitle} · ${tx.amount.formatCurrency(wallet?.currency?.symbol)}',
        if (legacy) l.loanReviewTerm,
      ].join('\n'),
      confirmLabel: l.dialogDeleteDelete,
      cancelLabel: l.dialogDeleteCancel,
    );
    if (confirmed != true || !mounted) return;
    await ref
        .read(loanNotifierProvider.notifier)
        .deletePayment(
          loan,
          payment,
          registerUndo: prepareUndoNotice(
            context,
            '${l.undoDeleted} · ${l.rfcLoanPayments} · ${loan.name}',
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final loanState = ref.watch(loanNotifierProvider);
    final settings = ref.watch(settingsNotifierProvider);

    listenProviderError(
      ref,
      context,
      provider: loanNotifierProvider,
      selectError: (s) => (s as LoanState?)?.error,
      clearError: () => ref.read(loanNotifierProvider.notifier).clearError(),
    );

    final loan = loanState.loanById(widget.loanId);

    if (loan == null) {
      return Scaffold(
        appBar: CustomAppBar(title: l10n.loansTitle),
        body: loanState.hasLoaded
            ? EmptyStateView(
                icon: Icons.account_balance_outlined,
                iconBuilder: (color) => NavIcon(
                  kind: NavIconKind.loans,
                  color: color,
                  isActive: true,
                  size: 34,
                ),
                title: l10n.loanNotFound,
                subtitle: '',
              )
            : const Center(child: CircularProgressIndicator()),
      );
    }

    final payments =
        loanState.paymentsByLoanId[loan.id] ?? const <LoanPayment>[];
    final schedule = LoanCalculator.buildRemainingSchedule(loan);
    final nextDate = loan.nextPaymentDate();
    final nextAmount =
        schedule.entries.firstOrNull?.payment ?? schedule.monthlyPayment;
    final sym = loan.currency.symbol;
    final roundUp = settings.isRoundUp;
    final primary = AppColors.primary(context);
    final onSurface = AppColors.onSurface(context);
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);
    final systemBottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      appBar: CustomAppBar(
        title: loan.name,
        actions: [
          HomeHeaderButton(
            icon: Icons.edit_outlined,
            tooltip: l10n.loanEditAction,
            onPressed: () => _editLoan(loan),
          ),
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'archive') {
                final notifier = ref.read(loanNotifierProvider.notifier);
                final notice = prepareUndoNotice(
                  context,
                  '${loan.isArchived ? l10n.undoRestored : l10n.loanClosedBadge} · ${loan.name}',
                );
                if (await notifier.toggleArchive(loan)) {
                  notice(
                    () => notifier.setArchiveStatus(loan.id, loan.isArchived),
                  );
                }
              } else if (value == 'delete') {
                await _deleteLoan(loan);
              }
            },
            itemBuilder: (_) => [
              if (!(loan.isArchived &&
                  loan.type != LoanType.creditCard &&
                  loan.remainingPrincipal <= 0.005))
                PopupMenuItem(
                  value: 'archive',
                  child: Text(
                    loan.isArchived
                        ? l10n.loanRestoreAction
                        : l10n.loanArchiveAction,
                  ),
                ),
              PopupMenuItem(
                value: 'delete',
                child: Text(
                  l10n.loanDeleteAction,
                  style: TextStyle(color: AppColors.errorOnSurface(context)),
                ),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 12, 16, systemBottom + 24),
        children: [
          AppCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (loan.type != LoanType.personalDebt)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Text(
                      l10n.loanFieldRemaining,
                      style: AppTextStyle.labelMd(color: onSurfaceVariant),
                    ),
                  ),
                if (loan.type == LoanType.personalDebt) ...[
                  Row(
                    children: [
                      if (loan.lender.isNotEmpty && loan.lender != loan.name)
                        Expanded(
                          child: Text(
                            loan.lender,
                            style: AppTextStyle.labelMd(
                              color: onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      if (loan.type == LoanType.personalDebt)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: loan.isOwedToMe
                                ? AppColors.incomeContainerColor(context)
                                : AppColors.expenseContainerColor(context),
                            borderRadius: AppRadius.fullAll,
                          ),
                          child: Text(
                            loan.isOwedToMe ? l10n.loanOwedToMe : l10n.loanIOwe,
                            style: AppTextStyle.labelSm(
                              color: loan.isOwedToMe
                                  ? AppColors.onIncomeContainerColor(context)
                                  : AppColors.onExpenseContainerColor(context),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    loan.remainingPrincipal.formatCurrency(
                      sym,
                      roundUp: roundUp,
                    ),
                    style: AppTextStyle.displayLgMobile(
                      color: loan.isOwedToMe
                          ? AppColors.incomeOnSurface(context)
                          : onSurface,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: AppRadius.fullAll,
                  child: LinearProgressIndicator(
                    value: loan.displayProgress,
                    minHeight: 8,
                    semanticsLabel: loan.name,
                    semanticsValue: '${(loan.displayProgress * 100).round()}%',
                    backgroundColor: AppColors.surfaceContainer(context),
                    color: loan.isClosed
                        ? AppColors.incomeOnSurface(context)
                        : (loan.isOwedToMe
                              ? AppColors.incomeOnSurface(context)
                              : primary),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Text(
                        loan.type == LoanType.creditCard
                            ? '${l10n.loanUsed} ${loan.remainingPrincipal.formatCurrency(sym, roundUp: roundUp)} / ${(loan.creditLimit ?? loan.principalAmount).formatCurrency(sym, roundUp: roundUp)}'
                            : '${l10n.loanPaidLabel} ${loan.paidPrincipal.formatCurrency(sym, roundUp: roundUp)}',
                        style: AppTextStyle.bodySm(color: onSurfaceVariant),
                      ),
                      Text(
                        '${(loan.displayProgress * 100).round()}%',
                        style: AppTextStyle.monoMd(color: primary),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 24),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns =
                        constraints.maxWidth >=
                            270 *
                                MediaQuery.textScalerOf(context).scale(14) /
                                14
                        ? 2
                        : 1;
                    final metrics = [
                      if (loan.lender.isNotEmpty &&
                          loan.lender != loan.name &&
                          loan.type != LoanType.personalDebt)
                        _MetricChip(
                          label: l10n.loanFieldLender,
                          value: loan.lender,
                        ),
                      _MetricChip(
                        label: loan.type == LoanType.creditCard
                            ? l10n.loanFieldCreditLimit
                            : l10n.loanFieldPrincipal,
                        value: loan.principalAmount.formatCurrency(
                          sym,
                          roundUp: roundUp,
                        ),
                      ),
                      if (loan.interestRate > 0)
                        _MetricChip(
                          label: l10n.loanFieldRate,
                          value:
                              '${LoanCalculator.formatInterestRate(loan.interestRate)}%',
                        ),
                      if (schedule.totalInterest > 0)
                        _MetricChip(
                          label: l10n.loanOverpaymentRemaining,
                          value: schedule.totalInterest.formatCurrency(
                            sym,
                            roundUp: roundUp,
                          ),
                        ),
                      if (loan.type == LoanType.creditCard)
                        _MetricChip(
                          label: l10n.loanAvailableCredit,
                          value: loan.availableCredit.formatCurrency(
                            sym,
                            roundUp: roundUp,
                          ),
                        ),
                    ];
                    return Wrap(
                      spacing: 16,
                      runSpacing: 12,
                      children: [
                        for (final metric in metrics)
                          SizedBox(
                            width:
                                (constraints.maxWidth - 16 * (columns - 1)) /
                                columns,
                            child: metric,
                          ),
                      ],
                    );
                  },
                ),
                if (!loan.isClosed && (nextDate != null || nextAmount > 0)) ...[
                  const Divider(height: 24),
                  Row(
                    children: [
                      Icon(Icons.event_rounded, color: primary, size: 21),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.loanNextPaymentDate,
                              style: AppTextStyle.bodySm(
                                color: onSurfaceVariant,
                              ),
                            ),
                            if (nextDate != null)
                              Text(
                                nextDate.toFormat('dd MMM yyyy'),
                                style: AppTextStyle.titleMd(color: onSurface),
                              ),
                          ],
                        ),
                      ),
                      if (nextAmount > 0)
                        Flexible(
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                nextAmount.formatCurrency(
                                  sym,
                                  roundUp: roundUp,
                                ),
                                style: AppTextStyle.monoTitleMd(
                                  color: loan.isOwedToMe
                                      ? AppColors.incomeOnSurface(context)
                                      : primary,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
                if (loan.notes.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    loan.notes,
                    style: AppTextStyle.bodySm(color: onSurfaceVariant),
                  ),
                ],
              ],
            ),
          ),
          if (!loan.isClosed && loan.remainingPrincipal > 0) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        foregroundColor: AppColors.onPrimary(context),
                        elevation: 0,
                        shape: const StadiumBorder(),
                      ),
                      onPressed: () =>
                          showLoanPaymentSheet(context, loan: loan),
                      icon: const Icon(Icons.payments_outlined, size: 18),
                      label: Text(
                        loan.isOwedToMe
                            ? l10n.loanReceiveAction
                            : l10n.loanPayAction,
                      ),
                    ),
                  ),
                ),
                if (loan.type != LoanType.personalDebt) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: onSurface,
                          side: BorderSide(
                            color: AppColors.outlineVariant(context),
                          ),
                          shape: const StadiumBorder(),
                        ),
                        onPressed: () => showLoanPaymentSheet(
                          context,
                          loan: loan,
                          initialEarly: true,
                        ),
                        icon: const Icon(Icons.fast_forward_rounded, size: 18),
                        label: Text(l10n.loanPaymentEarly),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
          const SizedBox(height: 16),
          LoanSegmentedControl<int>(
            selected: _tabIndex,
            onChanged: (v) => setState(() => _tabIndex = v),
            items: [
              LoanSegmentItem(value: 0, label: l10n.loanScheduleTab),
              LoanSegmentItem(
                value: 1,
                label: '${l10n.loanHistoryTab} (${payments.length})',
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_tabIndex == 0)
            if (schedule.entries.isEmpty)
              AppCard(
                padding: const EdgeInsets.all(20),
                child: Center(
                  child: Text(
                    l10n.loanNoSchedule,
                    style: AppTextStyle.bodyMd(color: onSurfaceVariant),
                  ),
                ),
              )
            else
              for (final entry in schedule.entries)
                _ScheduleRow(
                  key: ValueKey(entry.monthIndex),
                  entry: entry,
                  symbol: sym,
                  roundUp: roundUp,
                )
          else if (payments.isEmpty)
            AppCard(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Text(
                  l10n.loanNoPayments,
                  style: AppTextStyle.bodyMd(color: onSurfaceVariant),
                ),
              ),
            )
          else
            AppCard(
              child: Column(
                children: [
                  for (var i = 0; i < payments.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    _PaymentRow(
                      payment: payments[i],
                      symbol: sym,
                      roundUp: roundUp,
                      onDelete: () => _deletePayment(loan, payments[i]),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppTextStyle.bodySm(
            color: AppColors.onSurfaceVariant(context),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTextStyle.monoMd(color: AppColors.onSurface(context)),
        ),
      ],
    );
  }
}

class _ScheduleRow extends StatelessWidget {
  const _ScheduleRow({
    super.key,
    required this.entry,
    required this.symbol,
    required this.roundUp,
  });

  final LoanScheduleEntry entry;
  final String symbol;
  final bool roundUp;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onSurface = AppColors.onSurface(context);
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);

    String money(double value) =>
        value.formatCurrency(symbol, roundUp: roundUp);
    return ExpansionTile(
      key: PageStorageKey((entry.monthIndex, entry.date)),
      backgroundColor: AppColors.surfaceContainerLowest(context),
      collapsedBackgroundColor: AppColors.surfaceContainerLowest(context),
      shape: Border(
        bottom: BorderSide(color: AppColors.outlineVariant(context)),
      ),
      collapsedShape: Border(
        bottom: BorderSide(color: AppColors.outlineVariant(context)),
      ),
      tilePadding: const EdgeInsets.symmetric(horizontal: 14),
      childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      title: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 4,
        children: [
          Text(
            entry.date.toFormat('dd MMM yyyy'),
            style: AppTextStyle.titleMd(color: onSurface),
          ),
          Text(
            money(entry.payment),
            style: AppTextStyle.monoMd(color: onSurface),
          ),
        ],
      ),
      children: [
        for (final (label, amount) in [
          (l10n.loanPrincipalPart, entry.principalPart),
          (l10n.loanInterestPart, entry.interestPart),
          (l10n.loanBalanceAfterPayment, entry.remainingPrincipal),
        ])
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    style: AppTextStyle.bodySm(color: onSurfaceVariant),
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(
                      money(amount),
                      textAlign: TextAlign.end,
                      style: AppTextStyle.labelMd(color: onSurface),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({
    required this.payment,
    required this.symbol,
    required this.roundUp,
    required this.onDelete,
  });

  final LoanPayment payment;
  final String symbol;
  final bool roundUp;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onSurface = AppColors.onSurface(context);
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);
    final formattedDate = payment.paymentDate.toFormat('dd MMM yyyy');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Icon(
            payment.isEarlyRepayment
                ? Icons.fast_forward_rounded
                : Icons.check_circle_outline_rounded,
            color: payment.isEarlyRepayment
                ? AppColors.primary(context)
                : AppColors.incomeOnSurface(context),
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  payment.isEarlyRepayment
                      ? l10n.loanPaymentEarly
                      : formattedDate,
                  style: AppTextStyle.titleMd(color: onSurface),
                ),
                Text(
                  [
                    if (payment.isEarlyRepayment) formattedDate,
                    '${l10n.loanPrincipalPart}: ${payment.principalPart.formatCurrency(symbol, roundUp: roundUp)}',
                    if (payment.interestPart > 0)
                      '${l10n.loanInterestPart}: ${payment.interestPart.formatCurrency(symbol, roundUp: roundUp)}',
                  ].join(' · '),
                  style: AppTextStyle.bodySm(color: onSurfaceVariant),
                ),
                if (payment.note.isNotEmpty)
                  Text(
                    payment.note,
                    style: AppTextStyle.bodySm(color: onSurfaceVariant),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          Text(
            payment.totalAmount.formatCurrency(symbol, roundUp: roundUp),
            style: AppTextStyle.monoMd(color: onSurface),
          ),
          IconButton(
            tooltip: l10n.loanDeleteAction,
            onPressed: onDelete,
            visualDensity: VisualDensity.compact,
            icon: Icon(
              Icons.delete_outline_rounded,
              size: 18,
              color: onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
