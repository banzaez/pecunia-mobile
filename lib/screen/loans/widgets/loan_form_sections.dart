part of '../loan_form_screen.dart';

class _LoanPreviewCard extends StatelessWidget {
  const _LoanPreviewCard({
    required this.monthlyPayment,
    required this.totalInterest,
    required this.currencySymbol,
    required this.roundUp,
    required this.l10n,
  });

  final double monthlyPayment;
  final double totalInterest;
  final String currencySymbol;
  final bool roundUp;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary(context);
    final onSurface = AppColors.onSurface(context);
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);
    return AppCard(
      color: AppColors.surfaceContainerLow(context),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.loanMonthlyPayment,
                  style: AppTextStyle.bodySm(color: onSurfaceVariant),
                ),
                const SizedBox(height: 4),
                Text(
                  monthlyPayment.formatCurrency(
                    currencySymbol,
                    roundUp: roundUp,
                  ),
                  style: AppTextStyle.monoTitleMd(color: primary),
                ),
              ],
            ),
          ),
          if (totalInterest > 0) ...[
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    l10n.loanTotalInterest,
                    style: AppTextStyle.bodySm(color: onSurfaceVariant),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    totalInterest.formatCurrency(
                      currencySymbol,
                      roundUp: roundUp,
                    ),
                    style: AppTextStyle.monoTitleMd(color: onSurface),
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

class _LoanScheduleCard extends StatelessWidget {
  const _LoanScheduleCard({
    required this.isCreditCard,
    required this.startDate,
    required this.graceEndDate,
    required this.paymentDay,
    required this.wallets,
    required this.selectedWallet,
    required this.locale,
    required this.l10n,
    required this.onPickDate,
    required this.onClearGraceEnd,
    required this.onPickPaymentDay,
    required this.onPickWallet,
    required this.onClearWallet,
  });

  final bool isCreditCard;
  final DateTime startDate;
  final DateTime? graceEndDate;
  final int paymentDay;
  final List<Wallet> wallets;
  final Wallet? selectedWallet;
  final String locale;
  final AppLocalizations l10n;
  final VoidCallback onPickDate;
  final VoidCallback onClearGraceEnd;
  final VoidCallback onPickPaymentDay;
  final VoidCallback onPickWallet;
  final VoidCallback onClearWallet;

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary(context);
    final outlineVariant = AppColors.outlineVariant(context);
    return AppCard(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          LoanParamRow(
            icon: Icons.calendar_today_rounded,
            iconColor: primary,
            iconBackgroundColor: AppColors.expenseContainerColor(context),
            label: isCreditCard
                ? l10n.loanFieldGraceEnd
                : l10n.loanFieldStartDate,
            value: isCreditCard
                ? (graceEndDate != null
                      ? graceEndDate!.toRelativeDateLabel(l10n, locale)
                      : l10n.loanNotSet)
                : startDate.toRelativeDateLabel(l10n, locale),
            isPlaceholder: isCreditCard && graceEndDate == null,
            onClear: isCreditCard && graceEndDate != null
                ? onClearGraceEnd
                : null,
            onTap: onPickDate,
          ),
          Divider(height: 1, thickness: 1, color: outlineVariant),
          LoanParamRow(
            icon: Icons.event_repeat_rounded,
            iconColor: primary,
            iconBackgroundColor: AppColors.expenseContainerColor(context),
            label: l10n.loanFieldPaymentDay,
            value: l10n.loanPaymentDayValue(paymentDay),
            trailingIcon: Icons.unfold_more_rounded,
            onTap: onPickPaymentDay,
          ),
          if (wallets.isNotEmpty) ...[
            Divider(height: 1, thickness: 1, color: outlineVariant),
            LoanParamRow(
              icon: Icons.account_balance_wallet_outlined,
              iconColor: AppColors.secondary(context),
              iconBackgroundColor: AppColors.incomeContainerColor(context),
              label: l10n.walletLabel,
              value: selectedWallet != null
                  ? '${selectedWallet!.name} · ${selectedWallet!.currency?.code ?? ''}'
                  : l10n.loanNotSet,
              isPlaceholder: selectedWallet == null,
              onClear: selectedWallet != null ? onClearWallet : null,
              onTap: onPickWallet,
            ),
          ],
        ],
      ),
    );
  }
}

class _LoanNotesCard extends StatelessWidget {
  const _LoanNotesCard({required this.controller, required this.labelText});

  final TextEditingController controller;
  final String labelText;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: TextField(
        controller: controller,
        minLines: 2,
        maxLines: 4,
        textInputAction: TextInputAction.done,
        style: AppTextStyle.bodyMd(color: AppColors.onSurface(context)),
        decoration: InputDecoration(
          labelText: labelText,
          labelStyle: AppTextStyle.bodySm(
            color: AppColors.onSurfaceVariant(context),
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          contentPadding: EdgeInsets.zero,
          isDense: true,
        ),
      ),
    );
  }
}

class _LoanSubmitBar extends StatelessWidget {
  const _LoanSubmitBar({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.isSaving,
    required this.onPressed,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;
  final bool isSaving;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface(context).withValues(alpha: 0.95),
        border: Border(top: BorderSide(color: AppColors.outlineVariant(context))),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: backgroundColor,
                foregroundColor: foregroundColor,
                elevation: 0,
                shape: const StadiumBorder(),
              ),
              onPressed: isSaving ? null : onPressed,
              icon: isSaving
                  ? SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: foregroundColor,
                      ),
                    )
                  : const Icon(Icons.check_rounded, size: 20),
              label: Text(label, style: AppTextStyle.button(color: foregroundColor)),
            ),
          ),
        ),
      ),
    );
  }
}
