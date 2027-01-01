import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/loan.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/currency_rate_notifier.dart';
import 'package:pecunia/providers/loan_notifier.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/screen/loans/widgets/loan_param_row.dart';
import 'package:pecunia/screen/loans/widgets/loan_segmented_control.dart';
import 'package:pecunia/screen/transaction_form/widgets/wallet_picker_sheet.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/amount_expression_parser.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/util/loan_calculator.dart';
import 'package:pecunia/widgets/app_bottom_sheet.dart';
import 'package:pecunia/widgets/app_card.dart';
import 'package:pecunia/widgets/fields/app_date_time_field.dart';
import 'package:pecunia/widgets/fields/base_field.dart';

Future<bool?> showLoanPaymentSheet(
  BuildContext context, {
  required Loan loan,
  bool initialEarly = false,
}) {
  return appBottomSheet<bool>(
    context,
    _LoanPaymentSheet(loan: loan, initialEarly: initialEarly),
  );
}

class _LoanPaymentSheet extends ConsumerStatefulWidget {
  const _LoanPaymentSheet({required this.loan, required this.initialEarly});

  final Loan loan;
  final bool initialEarly;

  @override
  ConsumerState<_LoanPaymentSheet> createState() => _LoanPaymentSheetState();
}

class _LoanPaymentSheetState extends ConsumerState<_LoanPaymentSheet> {
  final _regularCtrl = TextEditingController();
  final _earlyCtrl = TextEditingController();
  TextEditingController get _principalCtrl =>
      _isEarly ? _earlyCtrl : _regularCtrl;
  final _interestCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  late bool _isEarly;
  EarlyRepaymentStrategy _strategy = EarlyRepaymentStrategy.reduceTerm;
  late DateTime _paymentDate;
  int? _walletId;
  bool _createTx = true;
  bool _isSaving = false;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _isEarly = widget.initialEarly;
    _paymentDate = DateTime.now();
    final wallets = ref.read(walletNotifierProvider).wallets;
    _walletId =
        widget.loan.walletId ?? (wallets.isNotEmpty ? wallets.first.id : null);
    _createTx = _walletId != null;
    _fillSuggestedAmounts();
  }

  void _fillSuggestedAmounts() {
    final split = LoanCalculator.nextPaymentSplit(
      widget.loan,
      applied: ref.read(loanNotifierProvider).regularPayments[widget.loan.id],
    );
    if (split.total > 0) {
      _regularCtrl.text = split.principal.toStringAsFixed(2);
      _interestCtrl.text = split.interest.toStringAsFixed(2);
    } else {
      _regularCtrl.clear();
      _interestCtrl.text = '0';
    }
  }

  @override
  void dispose() {
    _regularCtrl.dispose();
    _earlyCtrl.dispose();
    _interestCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  double? _parse(String raw) =>
      raw.isEmpty ? 0 : AmountExpressionParser.evaluate(raw);

  Wallet? _selectedWallet(List<Wallet> wallets) {
    if (_walletId == null) return null;
    for (final w in wallets) {
      if (w.id == _walletId) return w;
    }
    return null;
  }

  Future<void> _pickWallet(List<Wallet> wallets) async {
    final selected = await appBottomSheet<Wallet>(
      context,
      WalletPickerSheet(wallets: wallets, selectedWalletId: _walletId ?? -1),
    );
    if (selected != null && mounted) {
      AppHaptics.selection();
      setState(() => _walletId = selected.id);
    }
  }

  Future<void> _submit(double principal, double interest, double? rate) async {
    if (_isSaving) return;
    final total = principal + interest;
    setState(() {
      _isSaving = true;
      _errorText = null;
    });
    AppHaptics.medium();

    final ok = await ref
        .read(loanNotifierProvider.notifier)
        .recordPayment(
          loan: widget.loan,
          totalAmount: total,
          confirmedRate: rate,
          principalPart: principal,
          interestPart: interest,
          paymentDate: _paymentDate,
          walletId: _createTx ? _walletId : null,
          createTransaction: _createTx && _walletId != null,
          isEarlyRepayment: _isEarly,
          strategy: _isEarly && widget.loan.type != LoanType.creditCard
              ? _strategy
              : null,
          note: _noteCtrl.text,
        );

    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      final providerError = ref.read(loanNotifierProvider).error;
      setState(() {
        _isSaving = false;
        _errorText = providerError ?? AppLocalizations.of(context).error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wallets = ref.watch(walletNotifierProvider).wallets;
    final settings = ref.watch(settingsNotifierProvider);
    final incoming = widget.loan.isOwedToMe;
    final paymentAction = incoming
        ? l10n.loanReceiveAction
        : l10n.loanPayAction;
    final primary = AppColors.primary(context);
    final onSurface = AppColors.onSurface(context);
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);
    final outlineVariant = AppColors.outlineVariant(context);
    final sym = widget.loan.currency.symbol;

    final principalVal = _parse(_principalCtrl.text);
    final interestVal = _isEarly ? 0.0 : _parse(_interestCtrl.text);
    final balance = widget.loan.remainingPrincipal;
    // The suggested principal is displayed to two decimal places.
    final exceedsBalance =
        principalVal != null &&
        principalVal > balance &&
        principalVal > double.parse(balance.toStringAsFixed(2));
    final totalVal =
        principalVal == null || interestVal == null || exceedsBalance
        ? 0.0
        : principalVal + interestVal;
    final canChangeSchedule =
        _isEarly && widget.loan.type != LoanType.creditCard;
    final earlyPreview = canChangeSchedule && totalVal > 0
        ? LoanCalculator.previewEarlyRepayment(
            loan: widget.loan,
            extraAmount: principalVal!,
            strategy: _strategy,
            fromDate: _paymentDate,
          )
        : null;

    final selectedWallet = _selectedWallet(wallets);
    final walletCurrency = selectedWallet?.currency;
    final missingWallet = _createTx && selectedWallet == null;
    final showConversionHint =
        _createTx &&
        walletCurrency != null &&
        walletCurrency.code != widget.loan.currency.code &&
        totalVal > 0;
    ref.watch(currencyRateNotifierProvider);
    final rates = ref.read(currencyRateNotifierProvider.notifier);
    final missingRate =
        showConversionHint &&
        !rates.hasKnownRate(widget.loan.currency.code, walletCurrency.code);
    final rate = showConversionHint && !missingRate
        ? rates.rateToBase(widget.loan.currency.code, walletCurrency.code)
        : null;
    final convertedAmount = totalVal * (rate ?? 1.0);

    return BottomSheetScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.loan.name,
              style: AppTextStyle.titleLg(color: onSurface),
            ),
            const SizedBox(height: 12),
            LoanSegmentedControl<bool>(
              selected: _isEarly,
              pillStyle: true,
              onChanged: (v) {
                setState(() {
                  _isEarly = v;
                  _errorText = null;
                });
              },
              items: [
                LoanSegmentItem(value: false, label: l10n.loanPaymentRegular),
                LoanSegmentItem(value: true, label: l10n.loanPaymentEarly),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                Text(
                  '${l10n.loanFieldRemaining} · ${balance.formatCurrency(sym)}',
                  style: AppTextStyle.bodySm(color: onSurfaceVariant),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _principalCtrl.text = balance.toStringAsFixed(2);
                    _errorText = null;
                  }),
                  child: Text(l10n.loanFullPrincipal),
                ),
              ],
            ),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, constraints) {
                final stacked =
                    _isEarly ||
                    constraints.maxWidth < 350 ||
                    MediaQuery.textScalerOf(context).scale(14) > 16;
                final fieldWidth = stacked
                    ? constraints.maxWidth
                    : (constraints.maxWidth - 10) / 2;
                return Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final principal in [true, if (!_isEarly) false])
                      SizedBox(
                        width: fieldWidth,
                        child: BaseField(
                          selectAllOnFocus: true,
                          controller: principal
                              ? _principalCtrl
                              : _interestCtrl,
                          textInputAction: principal && !_isEarly
                              ? TextInputAction.next
                              : TextInputAction.done,
                          errorText:
                              (principal ? principalVal : interestVal) == null
                              ? l10n.shoppingItemInvalidNumber
                              : null,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.,]'),
                            ),
                          ],
                          onChanged: (_) => setState(() => _errorText = null),
                          labelText: principal
                              ? l10n.loanPrincipalPart
                              : l10n.loanInterestPart,
                          suffixText: sym,
                        ),
                      ),
                  ],
                );
              },
            ),
            if (exceedsBalance)
              Semantics(
                liveRegion: true,
                child: Text(
                  l10n.loanPaymentExceedsBalance,
                  style: AppTextStyle.bodySm(
                    color: AppColors.errorOnSurface(context),
                  ),
                ),
              ),
            if (totalVal > 0 && principalVal != null && principalVal > 0)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '${l10n.loanBalanceAfterPayment} · ${(balance - principalVal).clamp(0.0, balance).formatCurrency(sym)}',
                  style: AppTextStyle.labelMd(color: onSurface),
                ),
              ),
            if (canChangeSchedule) ...[
              const SizedBox(height: 12),
              LoanSegmentedControl<EarlyRepaymentStrategy>(
                selected: _strategy,
                pillStyle: true,
                onChanged: (v) => setState(() => _strategy = v),
                items: [
                  LoanSegmentItem(
                    value: EarlyRepaymentStrategy.reduceTerm,
                    label: l10n.loanStrategyReduceTerm,
                  ),
                  LoanSegmentItem(
                    value: EarlyRepaymentStrategy.reducePayment,
                    label: l10n.loanStrategyReducePayment,
                  ),
                ],
              ),
              if (earlyPreview != null) ...[
                const SizedBox(height: 10),
                AppCard(
                  color: AppColors.incomeContainerColor(context),
                  borderColor: AppColors.incomeOnSurface(context)
                      .withValues(alpha: 0.25),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: 8,
                        children: [
                          Text(
                            l10n.loanSavedInterest,
                            style: AppTextStyle.bodySm(
                              color: AppColors.onIncomeContainerColor(context),
                            ),
                          ),
                          Text(
                            earlyPreview.savedInterest.formatCurrency(
                              sym,
                              roundUp: settings.isRoundUp,
                            ),
                            style: AppTextStyle.monoTitleMd(
                              color: AppColors.onIncomeContainerColor(context),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        spacing: 8,
                        children: [
                          Text(
                            _strategy == EarlyRepaymentStrategy.reduceTerm
                                ? l10n.loanMonthsSaved
                                : l10n.loanNewMonthlyPayment,
                            style: AppTextStyle.bodySm(
                              color: AppColors.onIncomeContainerColor(context),
                            ),
                          ),
                          Text(
                            _strategy == EarlyRepaymentStrategy.reduceTerm
                                ? '${earlyPreview.monthsSaved}'
                                : earlyPreview.newMonthlyPayment.formatCurrency(
                                    sym,
                                    roundUp: settings.isRoundUp,
                                  ),
                            style: AppTextStyle.monoTitleMd(
                              color: AppColors.onIncomeContainerColor(context),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ],
            const SizedBox(height: 12),
            if (wallets.isNotEmpty || _createTx)
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  l10n.loanCreateTransaction,
                  style: AppTextStyle.bodyMd(color: onSurface),
                ),
                subtitle: missingWallet
                    ? Text(
                        l10n.walletFieldEmpty,
                        style: AppTextStyle.bodySm(
                          color: AppColors.errorOnSurface(context),
                        ),
                      )
                    : null,
                value: _createTx,
                onChanged: (v) => setState(() => _createTx = v),
              ),
            AppCard(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  AppDateTimeField(
                    dateLabel: l10n.loanPaymentDate,
                    iconColor: primary,
                    value: _paymentDate,
                    onChanged: (value) => setState(() => _paymentDate = value),
                  ),
                  if (wallets.isNotEmpty && _createTx) ...[
                    Divider(height: 1, thickness: 1, color: outlineVariant),
                    LoanParamRow(
                      icon: Icons.account_balance_wallet_outlined,
                      iconColor: AppColors.secondary(context),
                      iconBackgroundColor: AppColors.incomeContainerColor(
                        context,
                      ),
                      label: l10n.walletLabel,
                      value: selectedWallet != null
                          ? '${selectedWallet.name} · ${selectedWallet.currency?.code ?? ''}'
                          : l10n.loanNotSet,
                      isPlaceholder: selectedWallet == null,
                      onTap: () => _pickWallet(wallets),
                    ),
                  ],
                ],
              ),
            ),
            if (missingRate)
              TextButton.icon(
                onPressed: () => context.push(AppRoute.currencyRates.path),
                icon: const Icon(Icons.currency_exchange),
                label: Text(
                  '${l10n.currencyRatesNoRateBadge} · ${widget.loan.currency.code} → ${walletCurrency.code} · ${l10n.currencyRatesTitle}',
                ),
              )
            else if (showConversionHint) ...[
              const SizedBox(height: 6),
              Text(
                l10n.loanWalletAmountHint(
                  convertedAmount.formatCurrency(
                    walletCurrency.symbol,
                    sign: incoming ? '+' : '−',
                  ),
                ),
                style: AppTextStyle.bodySm(color: onSurfaceVariant),
              ),
            ],
            const SizedBox(height: 10),
            BaseField(controller: _noteCtrl, labelText: l10n.loanFieldNotes),
            if (_errorText != null) ...[
              const SizedBox(height: 10),
              Text(
                _errorText!,
                style: AppTextStyle.bodySm(
                  color: AppColors.errorOnSurface(context),
                ),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primary,
                  foregroundColor: AppColors.onPrimary(context),
                  elevation: 0,
                  shape: const StadiumBorder(),
                ),
                onPressed:
                    totalVal > 0 &&
                        totalVal.isFinite &&
                        !missingWallet &&
                        !missingRate &&
                        !_isSaving
                    ? () => _submit(principalVal!, interestVal!, rate)
                    : null,
                child: _isSaving
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.onPrimary(context),
                        ),
                      )
                    : FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          totalVal > 0
                              ? '$paymentAction · ${totalVal.formatCurrency(sym)}'
                              : paymentAction,
                          style: AppTextStyle.button(
                            color: AppColors.onPrimary(context),
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
