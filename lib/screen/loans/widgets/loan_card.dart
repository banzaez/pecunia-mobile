part of '../loans_screen.dart';

class _LoanCard extends StatelessWidget {
  const _LoanCard({
    required this.loan,
    required this.featured,
    required this.nextAmount,
    required this.roundUp,
    required this.onTap,
    this.onQuickPay,
  });

  final Loan loan;
  final bool featured;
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
    final pct = (loan.displayProgress * 100).round();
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

    final stackBalance =
        MediaQuery.sizeOf(context).width <
        MediaQuery.textScalerOf(context).scale(360);
    final balances = <Widget>[
      Text(
        loan.remainingPrincipal.formatCurrency(sym, roundUp: roundUp),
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
    ];
    return AppCard(
      borderColor: featured ? primary.withValues(alpha: 0.42) : null,
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (featured) ...[
                  Text(
                    l10n.loanNextPaymentDate,
                    style: AppTextStyle.labelMd(color: primary),
                  ),
                  const SizedBox(height: 10),
                ],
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
                            maxLines: 2,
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
                    if (!stackBalance) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: balances,
                        ),
                      ),
                    ],
                  ],
                ),
                if (stackBalance) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: balances,
                  ),
                ],
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: AppRadius.fullAll,
                  child: LinearProgressIndicator(
                    value: loan.displayProgress,
                    minHeight: 6,
                    semanticsLabel: loan.name,
                    semanticsValue: '$pct%',
                    backgroundColor: AppColors.surfaceContainer(context),
                    color: progressColor,
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Text(
                        loan.isClosed
                            ? l10n.loanClosedBadge
                            : loan.type == LoanType.creditCard
                            ? '${l10n.loanUsed} ${loan.remainingPrincipal.formatCurrency(sym, roundUp: roundUp)} / ${(loan.creditLimit ?? loan.principalAmount).formatCurrency(sym, roundUp: roundUp)}'
                            : '${l10n.loanPaidLabel} ${loan.paidPrincipal.formatCurrency(sym, roundUp: roundUp)}',
                        style: AppTextStyle.bodySm(color: onSurfaceVariant),
                      ),
                      Text(
                        '$pct%',
                        style: AppTextStyle.monoSm(color: onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                if (!loan.isClosed &&
                    nextAmount > 0 &&
                    (nextDate != null || onQuickPay != null)) ...[
                  const SizedBox(height: 8),
                  Divider(height: 1, thickness: 1, color: outlineVariant),
                  const SizedBox(height: 8),
                  _paymentFooter(context, nextDate, days),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _paymentFooter(BuildContext context, DateTime? date, int days) {
    final l = AppLocalizations.of(context);
    final incoming = loan.isOwedToMe;
    final foreground = featured
        ? AppColors.onPrimary(context)
        : incoming
        ? AppColors.onIncomeContainerColor(context)
        : AppColors.onExpenseContainerColor(context);
    final due = switch (days) {
      < 0 when !incoming => l.loanOverdueDays(days.abs()),
      0 when !incoming => l.loanDueToday,
      > 0 when !incoming && date != null =>
        '${date.formatDDMMM} · ${l.loanDueInDays(days)}',
      _ => date?.formatDDMMM,
    };
    final caption = Text(
      due ?? '',
      style: AppTextStyle.bodySm(
        color: !incoming && days <= 0
            ? AppColors.errorOnSurface(context)
            : AppColors.onSurfaceVariant(context),
      ),
    );
    final amount = nextAmount > 0
        ? Text(
            nextAmount.formatCurrency(loan.currency.symbol, roundUp: roundUp),
            key: ValueKey('next_payment_${loan.id}'),
            style: AppTextStyle.monoMd(color: AppColors.onSurface(context)),
          )
        : null;
    final action = onQuickPay == null
        ? null
        : Material(
            color: featured
                ? AppColors.primary(context)
                : incoming
                ? AppColors.incomeContainerColor(context)
                : AppColors.expenseContainerColor(context),
            borderRadius: AppRadius.fullAll,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onQuickPay,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                child: Text(
                  incoming ? l.loanReceiveAction : l.loanPayAction,
                  textAlign: TextAlign.center,
                  style: AppTextStyle.labelMd(color: foreground),
                ),
              ),
            ),
          );
    if (date == null) {
      return action == null
          ? const SizedBox.shrink()
          : Align(alignment: Alignment.centerRight, child: action);
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow =
            constraints.maxWidth <
            270 * MediaQuery.textScalerOf(context).scale(14) / 14;
        if (narrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                runSpacing: 4,
                children: [caption, ?amount],
              ),
              if (action != null) ...[const SizedBox(height: 8), action],
            ],
          );
        }
        return Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  caption,
                  if (amount != null) ...[const SizedBox(height: 2), amount],
                ],
              ),
            ),
            if (action != null) ...[const SizedBox(width: 12), action],
          ],
        );
      },
    );
  }
}
