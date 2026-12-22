part of '../loans_screen.dart';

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
  });

  final double totalDebt;
  final double totalMonthly;
  final double totalOwedToMe;
  final String currencySymbol;
  final bool roundUp;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final income = AppColors.incomeOnSurface(context);
    final onlyIncoming = totalDebt <= 0 && totalOwedToMe > 0;
    final metrics = [
      (
        onlyIncoming ? l10n.loanOwedToMe : l10n.loansTotalDebt,
        onlyIncoming ? totalOwedToMe : totalDebt,
        onlyIncoming ? income : AppColors.onSurface(context),
      ),
      if (totalMonthly > 0)
        (
          l10n.loanMonthlyPayment,
          totalMonthly,
          AppColors.expenseAccent(context),
        ),
      if (!onlyIncoming && totalOwedToMe > 0)
        (l10n.loanOwedToMe, totalOwedToMe, income),
    ];
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
          final width =
              constraints.maxWidth >= 280 * scale && metrics.length > 1
              ? (constraints.maxWidth - 16) / 2
              : constraints.maxWidth;
          return Wrap(
            spacing: 16,
            runSpacing: 14,
            children: [
              for (final (label, amount, color) in metrics)
                SizedBox(
                  width: width,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: AppTextStyle.labelMd(
                          color: AppColors.onSurfaceVariant(context),
                        ),
                      ),
                      const SizedBox(height: 5),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          amount.formatCurrency(
                            currencySymbol,
                            roundUp: roundUp,
                          ),
                          style: AppTextStyle.titleLg(color: color).copyWith(
                            fontSize: 23,
                            fontFeatures: AppTextStyle.tabularFigures,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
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
