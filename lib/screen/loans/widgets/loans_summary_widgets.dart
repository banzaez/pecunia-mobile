part of '../loans_screen.dart';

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
    if (metrics.length > 1) {
      String money(double v) =>
          v.formatCurrency(currencySymbol, roundUp: roundUp);
      return AppCard(
        child: Material(
          type: MaterialType.transparency,
          child: ExpansionTile(
            title: Text(
              metrics.first.$1,
              style: AppTextStyle.labelMd(
                color: AppColors.onSurfaceVariant(context),
              ),
            ),
            subtitle: Text(
              money(metrics.first.$2),
              style: AppTextStyle.titleLg(color: metrics.first.$3),
            ),
            children: [
              for (final (label, amount, color) in metrics.skip(1))
                ListTile(
                  title: Text(label),
                  subtitle: Text(money(amount), style: TextStyle(color: color)),
                ),
            ],
          ),
        ),
      );
    }
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            metrics.first.$1,
            style: AppTextStyle.labelMd(
              color: AppColors.onSurfaceVariant(context),
            ),
          ),
          Text(
            metrics.first.$2.formatCurrency(currencySymbol, roundUp: roundUp),
            style: AppTextStyle.titleLg(color: metrics.first.$3),
          ),
        ],
      ),
    );
  }
}
