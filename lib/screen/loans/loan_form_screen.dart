import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/currency.dart';
import 'package:pecunia/models/loan.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/loan_notifier.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/screen/loans/widgets/loan_param_row.dart';
import 'package:pecunia/screen/loans/widgets/loan_segmented_control.dart';
import 'package:pecunia/screen/loans/widgets/payment_day_picker_sheet.dart';
import 'package:pecunia/screen/transaction_form/widgets/wallet_picker_sheet.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/amount_expression_parser.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/util/loan_calculator.dart';
import 'package:pecunia/util/reveal_field.dart';
import 'package:pecunia/widgets/app_bottom_sheet.dart';
import 'package:pecunia/widgets/app_card.dart';
import 'package:pecunia/widgets/app_date_picker.dart';
import 'package:pecunia/widgets/custom_app_bar.dart';
import 'package:pecunia/widgets/fields/base_field.dart';
import 'package:pecunia/widgets/fields/currency_picker_sheet.dart';
import 'package:pecunia/widgets/provider_error_listener.dart';
import 'package:pecunia/widgets/settings_section.dart';

enum _LoanCategory { credit, creditCard, personalDebt }

class LoanFormScreen extends ConsumerStatefulWidget {
  const LoanFormScreen({super.key, this.existing});

  final Loan? existing;

  @override
  ConsumerState<LoanFormScreen> createState() => _LoanFormScreenState();
}

class _LoanFormScreenState extends ConsumerState<LoanFormScreen> {
  final _amountKey = GlobalKey();
  final _nameKey = GlobalKey();
  final _remainingKey = GlobalKey();
  final _termKey = GlobalKey();
  final _rateKey = GlobalKey();
  final _graceKey = GlobalKey();
  final _nameCtrl = TextEditingController();
  final _lenderCtrl = TextEditingController();
  final _principalCtrl = TextEditingController();
  final _remainingCtrl = TextEditingController();
  final _rateCtrl = TextEditingController();
  final _termCtrl = TextEditingController();
  final _graceDaysCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  late _LoanCategory _category;
  LoanType _creditScheme = LoanType.annuity;
  late Currency _currency;
  late DateTime _startDate;
  DateTime? _graceEndDate;
  late int _paymentDay;
  int? _walletId;
  bool _isOwedToMe = false;
  bool _remainingTouched = false;
  bool _paymentDayChosen = false;
  final _rateFocus = FocusNode();
  bool _isSaving = false;

  String? _nameError;
  String? _amountError;
  String? _remainingError;
  String? _termError;
  String? _rateError;
  String? _graceError;

  bool get _isEditing => widget.existing != null;

  LoanType get _type => switch (_category) {
    _LoanCategory.credit => _creditScheme,
    _LoanCategory.creditCard => LoanType.creditCard,
    _LoanCategory.personalDebt => LoanType.personalDebt,
  };

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    final defaultCurrency =
        ref.read(settingsNotifierProvider).currency ?? Loan.defaultCurrency;
    final wallets = ref.read(walletNotifierProvider).wallets;

    if (existing != null) {
      _category = switch (existing.type) {
        LoanType.annuity || LoanType.differentiated => _LoanCategory.credit,
        LoanType.creditCard => _LoanCategory.creditCard,
        LoanType.personalDebt => _LoanCategory.personalDebt,
      };
      if (existing.type == LoanType.annuity ||
          existing.type == LoanType.differentiated) {
        _creditScheme = existing.type;
      }
      _currency = existing.currency;
      _startDate = existing.startDate;
      _graceEndDate = existing.graceEndDate;
      _paymentDay = existing.paymentDay.clamp(1, 31);
      _walletId = existing.walletId;
      _isOwedToMe = existing.isOwedToMe;
      _remainingTouched = true;
      _nameCtrl.text =
          existing.type == LoanType.personalDebt &&
              existing.name == existing.lender
          ? ''
          : existing.name;
      _lenderCtrl.text = existing.lender;
      _principalCtrl.text = _fmtInput(
        existing.type == LoanType.creditCard
            ? (existing.creditLimit ?? existing.principalAmount)
            : existing.principalAmount,
      );
      _remainingCtrl.text = _fmtInput(existing.remainingPrincipal);
      _rateCtrl.text = existing.interestRate > 0
          ? _fmtInput(existing.interestRate)
          : '';
      _termCtrl.text = existing.termMonths > 0
          ? existing.termMonths.toString()
          : '';
      _graceDaysCtrl.text = existing.gracePeriodDays?.toString() ?? '';
      _notesCtrl.text = existing.notes;
    } else {
      _category = _LoanCategory.credit;
      _creditScheme = LoanType.annuity;
      _currency = defaultCurrency;
      final now = DateTime.now();
      _startDate = DateTime(now.year, now.month, now.day);
      _paymentDay = now.day;
      _termCtrl.text = '12';
      _walletId = wallets.isNotEmpty ? wallets.first.id : null;
    }
  }

  String _fmtInput(double v) =>
      v == v.truncateToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);

  void _syncRemainingIfUntouched() {
    if (!_remainingTouched && _type != LoanType.creditCard) {
      _remainingCtrl.text = _principalCtrl.text;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _lenderCtrl.dispose();
    _principalCtrl.dispose();
    _remainingCtrl.dispose();
    _rateFocus.dispose();
    _rateCtrl.dispose();
    _termCtrl.dispose();
    _graceDaysCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  double? get _principal =>
      AmountExpressionParser.evaluate(_principalCtrl.text);

  double? get _remaining {
    if (_remainingCtrl.text.isEmpty) {
      return _type == LoanType.creditCard ? 0 : _principal;
    }
    return AmountExpressionParser.evaluate(_remainingCtrl.text);
  }

  double? get _rate => _rateCtrl.text.isEmpty
      ? 0
      : AmountExpressionParser.evaluate(_rateCtrl.text);

  int get _term => int.tryParse(_termCtrl.text) ?? 0;
  bool get _validTerm => _term >= 1 && _term <= 600;

  Wallet? _selectedWallet(List<Wallet> wallets) {
    if (_walletId == null) return null;
    for (final w in wallets) {
      if (w.id == _walletId) return w;
    }
    return null;
  }

  void _onCategoryChanged(_LoanCategory next) {
    setState(() {
      _category = next;
      _nameError = null;
      _amountError = null;
      _remainingError = null;
      _termError = null;
      _rateError = null;
      _graceError = null;
      if (!_isEditing && !_remainingTouched) {
        _remainingCtrl.text = next == _LoanCategory.creditCard
            ? ''
            : _principalCtrl.text;
      }
    });
  }

  Future<void> _pickCurrency() async {
    final favoriteCode = ref.read(settingsNotifierProvider).currency?.code;
    final selected = await appBottomSheet<Currency>(
      context,
      CurrencyPickerSheet(
        selectedCode: _currency.code,
        favoriteCode: favoriteCode,
      ),
    );
    if (selected != null && mounted) {
      AppHaptics.selection();
      setState(() => _currency = selected);
    }
  }

  Future<void> _pickDate({required bool isGraceEnd}) async {
    final initial = isGraceEnd ? (_graceEndDate ?? DateTime.now()) : _startDate;
    final picked = await showAppDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(DateTime.now().year + 40),
    );
    if (picked != null && mounted) {
      setState(() {
        if (isGraceEnd) {
          _graceEndDate = picked;
        } else {
          _startDate = picked;
          if (!_isEditing && !_paymentDayChosen) _paymentDay = picked.day;
        }
      });
    }
  }

  Future<void> _pickPaymentDay() async {
    final picked = await showPaymentDayPickerSheet(
      context,
      selectedDay: _paymentDay,
    );
    if (picked != null && mounted) {
      setState(() {
        _paymentDay = picked;
        _paymentDayChosen = true;
      });
    }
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

  void _popSuccess() {
    final router = GoRouter.maybeOf(context);
    if (router != null && router.canPop()) {
      router.pop(true);
    } else {
      Navigator.of(context).maybePop(true);
    }
  }

  Future<void> _submit() async {
    if (_isSaving) return;
    final l10n = AppLocalizations.of(context);
    final title = _nameCtrl.text.trim();
    final name = title.isEmpty && _type == LoanType.personalDebt
        ? _lenderCtrl.text.trim()
        : title;
    final principal = _principal ?? 0;
    final remaining = _remaining;
    final rate = _rate;
    final graceDays = int.tryParse(_graceDaysCtrl.text);
    final isCard = _type == LoanType.creditCard;
    setState(() {
      _amountError = principal <= 0 ? l10n.loanValidationAmount : null;
      _nameError = name.isEmpty ? l10n.loanValidationName : null;
      _remainingError = remaining == null
          ? l10n.shoppingItemInvalidNumber
          : !isCard && principal > 0 && remaining > principal
          ? l10n.loanValidationRemainingExceedsPrincipal
          : null;
      _termError = !isCard && !_validTerm ? l10n.loanValidationTerm : null;
      _rateError = rate == null || rate > 999 ? l10n.loanValidationRate : null;
      _graceError =
          isCard && _graceDaysCtrl.text.isNotEmpty && graceDays == null
          ? l10n.shoppingItemInvalidNumber
          : null;
    });
    for (final (error, key) in [
      (_amountError, _amountKey),
      (_nameError, _nameKey),
      (_remainingError, _remainingKey),
      (_termError, _termKey),
      (_rateError, _rateKey),
      (_graceError, _graceKey),
    ]) {
      if (error != null) {
        revealField(context, key);
        return;
      }
    }

    final now = DateTime.now();

    final loan = Loan(
      id: widget.existing?.id ?? 0,
      name: name,
      lender: _lenderCtrl.text.trim(),
      type: _type,
      currency: _currency,
      principalAmount: principal,
      remainingPrincipal: remaining!,
      interestRate: rate!,
      termMonths: isCard ? 0 : _term,
      startDate: _startDate,
      paymentDay: _paymentDay.clamp(1, 31),
      walletId: _walletId,
      creditLimit: _type == LoanType.creditCard ? principal : null,
      gracePeriodDays: _type == LoanType.creditCard ? graceDays : null,
      graceEndDate: _type == LoanType.creditCard ? _graceEndDate : null,
      isOwedToMe: _type == LoanType.personalDebt ? _isOwedToMe : false,
      isArchived: widget.existing?.isArchived ?? false,
      notes: _notesCtrl.text.trim(),
      createdAt: widget.existing?.createdAt ?? now,
      updatedAt: now,
    );

    setState(() => _isSaving = true);
    AppHaptics.medium();
    final savedId = await ref
        .read(loanNotifierProvider.notifier)
        .saveLoan(loan);
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (savedId != null) {
      _popSuccess();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final wallets = ref.watch(walletNotifierProvider.select((s) => s.wallets));
    final settings = ref.watch(settingsNotifierProvider);

    listenProviderError(
      ref,
      context,
      provider: loanNotifierProvider,
      selectError: (s) => (s as LoanState?)?.error,
      clearError: () => ref.read(loanNotifierProvider.notifier).clearError(),
    );

    final primary = AppColors.primary(context);
    final onSurface = AppColors.onSurface(context);
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);
    final outlineVariant = AppColors.outlineVariant(context);
    final selectedWallet = _selectedWallet(wallets);

    final principal = _principal ?? 0;
    final remaining = _remaining ?? 0;
    final rate = _rate;
    final previewSchedule =
        _category == _LoanCategory.credit &&
            remaining > 0 &&
            remaining <= principal &&
            rate != null &&
            rate <= 999 &&
            _validTerm
        ? LoanCalculator.buildRemainingSchedule(
            Loan(
              name: '',
              type: _creditScheme,
              currency: _currency,
              principalAmount: principal,
              remainingPrincipal: remaining,
              interestRate: rate,
              termMonths: _term,
              startDate: _startDate,
              paymentDay: _paymentDay,
              createdAt: _startDate,
              updatedAt: _startDate,
            ),
          )
        : null;

    final createLabel = switch (_category) {
      _LoanCategory.credit => l10n.loanCreateAction,
      _LoanCategory.creditCard => l10n.loanAddCard,
      _LoanCategory.personalDebt => l10n.loanAddDebt,
    };
    final isOwedToMePositive =
        _category == _LoanCategory.personalDebt && _isOwedToMe;
    final ctaBg = isOwedToMePositive
        ? AppColors.incomeOnSurface(context)
        : primary;
    final ctaFg = isOwedToMePositive
        ? AppColors.onIncome
        : AppColors.onPrimary(context);

    final nameField = BaseField(
      textCapitalization: TextCapitalization.sentences,
      key: _nameKey,
      controller: _nameCtrl,
      labelText: l10n.loanFieldName,
      hintText:
          _type == LoanType.personalDebt && _lenderCtrl.text.trim().isNotEmpty
          ? l10n.shoppingListLimitHint
          : null,
      errorText: _nameError,
      textInputAction: TextInputAction.next,
      onChanged: (_) {
        if (_nameError != null) {
          setState(() => _nameError = null);
        }
      },
    );
    final lenderField = BaseField(
      key: const ValueKey('loan_lender'),
      textCapitalization: TextCapitalization.words,
      controller: _lenderCtrl,
      onChanged: (value) {
        if (_type == LoanType.personalDebt) {
          setState(() {
            if (value.trim().isNotEmpty) _nameError = null;
          });
        }
      },
      labelText: _type == LoanType.personalDebt
          ? l10n.loanFieldPerson
          : l10n.loanFieldLender,
      textInputAction: TextInputAction.next,
    );

    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: CustomAppBar(
        title: _isEditing
            ? l10n.loanEditAction
            : _category == _LoanCategory.credit
            ? l10n.loanFormNewTitle
            : createLabel,
      ),
      body: Column(
        children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () => FocusScope.of(context).unfocus(),
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. 3-way Type Selector
                    LoanSegmentedControl<_LoanCategory>(
                      selected: _category,
                      onChanged: _onCategoryChanged,
                      items: [
                        LoanSegmentItem(
                          value: _LoanCategory.credit,
                          label: l10n.loanCategoryCredit,
                          icon: Icons.account_balance_rounded,
                        ),
                        LoanSegmentItem(
                          value: _LoanCategory.creditCard,
                          label: l10n.loanTypeCreditCard,
                          icon: Icons.credit_card_rounded,
                        ),
                        LoanSegmentItem(
                          value: _LoanCategory.personalDebt,
                          label: l10n.loanTypePersonalDebt,
                          icon: Icons.handshake_rounded,
                        ),
                      ],
                    ),

                    // 2. Contextual Sub-toggle
                    if (_category == _LoanCategory.personalDebt) ...[
                      AppSpaces.v10,
                      LoanSegmentedControl<bool>(
                        selected: _isOwedToMe,
                        pillStyle: true,
                        onChanged: (v) => setState(() => _isOwedToMe = v),
                        items: [
                          LoanSegmentItem(
                            value: false,
                            label: l10n.loanIOwe,
                            activeColor: AppColors.expense,
                          ),
                          LoanSegmentItem(
                            value: true,
                            label: l10n.loanOwedToMe,
                            activeColor: AppColors.incomeOnSurface(context),
                          ),
                        ],
                      ),
                    ],

                    AppSpaces.v14,

                    // 3. Hero Amount Card
                    _HeroPrincipalCard(
                      key: _amountKey,
                      label: switch (_category) {
                        _LoanCategory.creditCard => l10n.loanFieldCreditLimit,
                        _LoanCategory.personalDebt => l10n.loanDebtAmount,
                        _LoanCategory.credit => l10n.loanFieldPrincipal,
                      },
                      controller: _principalCtrl,
                      currency: _currency,
                      errorText: _amountError,
                      onPickCurrency: _pickCurrency,
                      onChanged: () {
                        setState(() {
                          _syncRemainingIfUntouched();
                          _amountError = null;
                          _remainingError = null;
                        });
                      },
                    ),

                    AppSpaces.v20,

                    // 4. Section: Basics
                    SettingsSectionHeader(title: l10n.loanSectionMain),
                    AppSpaces.v8,
                    if (_type == LoanType.personalDebt) ...[
                      lenderField,
                      AppSpaces.v10,
                      nameField,
                    ] else ...[
                      nameField,
                      AppSpaces.v10,
                      lenderField,
                    ],

                    AppSpaces.v20,

                    // 5. Section: Terms
                    SettingsSectionHeader(title: l10n.loanSectionTerms),
                    AppSpaces.v8,
                    BaseField(
                      key: _remainingKey,
                      selectAllOnFocus: true,
                      controller: _remainingCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      labelText: l10n.loanFieldRemaining,
                      hintText: _type == LoanType.creditCard
                          ? '0'
                          : _principalCtrl.text,
                      suffixText: _currency.symbol,
                      textInputAction: TextInputAction.next,
                      errorText: _remainingError,
                      onChanged: (_) => setState(() {
                        _remainingTouched = _remainingCtrl.text.isNotEmpty;
                        _remainingError = null;
                      }),
                    ),
                    AppSpaces.v10,
                    if (_type != LoanType.creditCard) ...[
                      BaseField(
                        key: _termKey,
                        selectAllOnFocus: true,
                        controller: _termCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        labelText: l10n.loanFieldTermMonths,
                        errorText: _termError,
                        textInputAction: TextInputAction.next,
                        onChanged: (_) => setState(() => _termError = null),
                        onFieldSubmitted: (_) => _rateFocus.requestFocus(),
                      ),
                      AppSpaces.v8,
                      LoanSegmentedControl<int>(
                        selected: _term,
                        pillStyle: true,
                        items: [
                          for (final months in [3, 6, 12, 24, 36])
                            LoanSegmentItem(value: months, label: '$months'),
                        ],
                        onChanged: (months) {
                          setState(() {
                            _termCtrl.text = '$months';
                            _termError = null;
                          });
                        },
                      ),
                      AppSpaces.v10,
                    ],
                    BaseField(
                      key: _rateKey,
                      selectAllOnFocus: true,
                      focusNode: _rateFocus,
                      controller: _rateCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      labelText: l10n.loanFieldRate,
                      hintText: '0',
                      suffixText: '%',
                      errorText: _rateError,
                      textInputAction: _type == LoanType.creditCard
                          ? TextInputAction.next
                          : TextInputAction.done,
                      onChanged: (_) => setState(() => _rateError = null),
                    ),
                    if (_type == LoanType.creditCard) ...[
                      AppSpaces.v10,
                      BaseField(
                        key: _graceKey,
                        controller: _graceDaysCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        labelText: l10n.loanFieldGraceDays,
                        errorText: _graceError,
                        textInputAction: TextInputAction.done,
                        onChanged: (_) => setState(() => _graceError = null),
                      ),
                    ],
                    if (_category == _LoanCategory.credit) ...[
                      AppSpaces.v10,
                      LoanSegmentedControl<LoanType>(
                        selected: _creditScheme,
                        pillStyle: true,
                        onChanged: (v) => setState(() => _creditScheme = v),
                        items: [
                          LoanSegmentItem(
                            value: LoanType.annuity,
                            label: l10n.loanTypeAnnuity,
                          ),
                          LoanSegmentItem(
                            value: LoanType.differentiated,
                            label: l10n.loanTypeDifferentiated,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          _creditScheme == LoanType.annuity
                              ? l10n.loanSchemeAnnuityHint
                              : l10n.loanSchemeDifferentiatedHint,
                          style: AppTextStyle.bodySm(color: onSurfaceVariant),
                        ),
                      ),
                    ],
                    if (previewSchedule != null &&
                        previewSchedule.monthlyPayment > 0) ...[
                      AppSpaces.v12,
                      AppCard(
                        color: AppColors.surfaceContainerLow(context),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.loanMonthlyPayment,
                                    style: AppTextStyle.bodySm(
                                      color: onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    previewSchedule.monthlyPayment
                                        .formatCurrency(
                                          _currency.symbol,
                                          roundUp: settings.isRoundUp,
                                        ),
                                    style: AppTextStyle.monoTitleMd(
                                      color: primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (previewSchedule.totalInterest > 0) ...[
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      l10n.loanTotalInterest,
                                      style: AppTextStyle.bodySm(
                                        color: onSurfaceVariant,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      previewSchedule.totalInterest
                                          .formatCurrency(
                                            _currency.symbol,
                                            roundUp: settings.isRoundUp,
                                          ),
                                      style: AppTextStyle.monoTitleMd(
                                        color: onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                    AppSpaces.v20,

                    // 6. Section: Schedule & wallet
                    SettingsSectionHeader(title: l10n.loanSectionSchedule),
                    AppSpaces.v8,
                    AppCard(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          LoanParamRow(
                            icon: Icons.calendar_today_rounded,
                            iconColor: primary,
                            iconBackgroundColor:
                                AppColors.expenseContainerColor(context),
                            label: _type == LoanType.creditCard
                                ? l10n.loanFieldGraceEnd
                                : l10n.loanFieldStartDate,
                            value: _type == LoanType.creditCard
                                ? (_graceEndDate != null
                                      ? _graceEndDate!.toFormat(
                                          'd MMMM yyyy',
                                          locale: locale,
                                        )
                                      : l10n.loanNotSet)
                                : _startDate.toFormat(
                                    'd MMMM yyyy',
                                    locale: locale,
                                  ),
                            isPlaceholder:
                                _type == LoanType.creditCard &&
                                _graceEndDate == null,
                            onClear:
                                _type == LoanType.creditCard &&
                                    _graceEndDate != null
                                ? () => setState(() => _graceEndDate = null)
                                : null,
                            onTap: () => _pickDate(
                              isGraceEnd: _type == LoanType.creditCard,
                            ),
                          ),
                          Divider(
                            height: 1,
                            thickness: 1,
                            color: outlineVariant,
                          ),
                          LoanParamRow(
                            icon: Icons.event_repeat_rounded,
                            iconColor: primary,
                            iconBackgroundColor:
                                AppColors.expenseContainerColor(context),
                            label: l10n.loanFieldPaymentDay,
                            value: l10n.loanPaymentDayValue(_paymentDay),
                            trailingIcon: Icons.unfold_more_rounded,
                            onTap: _pickPaymentDay,
                          ),
                          if (wallets.isNotEmpty) ...[
                            Divider(
                              height: 1,
                              thickness: 1,
                              color: outlineVariant,
                            ),
                            LoanParamRow(
                              icon: Icons.account_balance_wallet_outlined,
                              iconColor: AppColors.secondary(context),
                              iconBackgroundColor:
                                  AppColors.incomeContainerColor(context),
                              label: l10n.walletLabel,
                              value: selectedWallet != null
                                  ? '${selectedWallet.name} · ${selectedWallet.currency?.code ?? ''}'
                                  : l10n.loanNotSet,
                              isPlaceholder: selectedWallet == null,
                              onClear: selectedWallet != null
                                  ? () => setState(() => _walletId = null)
                                  : null,
                              onTap: () => _pickWallet(wallets),
                            ),
                          ],
                        ],
                      ),
                    ),

                    AppSpaces.v12,

                    // 7. Notes Card
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: TextField(
                        controller: _notesCtrl,
                        minLines: 2,
                        maxLines: 4,
                        textInputAction: TextInputAction.done,
                        style: AppTextStyle.bodyMd(color: onSurface),
                        decoration: InputDecoration(
                          labelText: l10n.loanFieldNotes,
                          labelStyle: AppTextStyle.bodySm(
                            color: onSurfaceVariant,
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                          contentPadding: EdgeInsets.zero,
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface(context).withValues(alpha: 0.95),
              border: Border(top: BorderSide(color: outlineVariant)),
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
                      backgroundColor: ctaBg,
                      foregroundColor: ctaFg,
                      elevation: 0,
                      shape: const StadiumBorder(),
                    ),
                    onPressed: _isSaving ? null : _submit,
                    icon: _isSaving
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: ctaFg,
                            ),
                          )
                        : const Icon(Icons.check_rounded, size: 20),
                    label: Text(
                      _isEditing ? l10n.loanSaveAction : createLabel,
                      style: AppTextStyle.button(color: ctaFg),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroPrincipalCard extends StatelessWidget {
  const _HeroPrincipalCard({
    super.key,
    required this.label,
    required this.controller,
    required this.currency,
    required this.onPickCurrency,
    required this.onChanged,
    this.errorText,
  });

  final String label;
  final TextEditingController controller;
  final Currency currency;
  final VoidCallback onPickCurrency;
  final VoidCallback onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null;
    final errorColor = AppColors.errorOnSurface(context);
    final onSurface = AppColors.onSurface(context);
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          borderColor: hasError ? errorColor : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: AppTextStyle.labelMd(color: onSurfaceVariant),
                    ),
                  ),
                  Material(
                    color: AppColors.surfaceContainerLow(context),
                    shape: StadiumBorder(
                      side: BorderSide(
                        color: AppColors.outlineVariant(context),
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onPickCurrency,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (currency.flag.isNotEmpty) ...[
                              Text(
                                currency.flag,
                                style: const TextStyle(fontSize: 15),
                              ),
                              const SizedBox(width: 6),
                            ],
                            Text(
                              currency.code,
                              style: AppTextStyle.labelMd(color: onSurface),
                            ),
                            const SizedBox(width: 2),
                            Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 16,
                              color: onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => onChanged(),
                      style: AppTextStyle.displayLgMobile(color: onSurface),
                      decoration: InputDecoration(
                        hintText: '0',
                        hintStyle: AppTextStyle.displayLgMobile(
                          color: onSurfaceVariant.withValues(alpha: 0.35),
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        contentPadding: EdgeInsets.zero,
                        isDense: true,
                      ),
                    ),
                  ),
                  if (currency.symbol.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Text(
                      currency.symbol,
                      style: AppTextStyle.headlineMd(
                        color: AppColors.neutralSecondary(context),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        if (errorText != null)
          Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.only(left: 12, top: 6),
              child: Text(
                errorText!,
                style: AppTextStyle.bodySm(color: errorColor),
              ),
            ),
          ),
      ],
    );
  }
}
