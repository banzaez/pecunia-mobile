import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/loan_payment.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/util/loan_calculator.dart';

class LoanMetricChip extends StatelessWidget {
  const LoanMetricChip({super.key, required this.label, required this.value});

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

class LoanScheduleRow extends StatelessWidget {
  const LoanScheduleRow({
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

class LoanPaymentRow extends StatelessWidget {
  const LoanPaymentRow({
    super.key,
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
