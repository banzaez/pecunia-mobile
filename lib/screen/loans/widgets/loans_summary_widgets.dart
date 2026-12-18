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
              Expanded(
                child: Text(
                  heroLabel,
                  style: AppTextStyle.bodySm(color: onSurfaceVariant),
                ),
              ),
              const SizedBox(width: 8),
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

