part of '../loan_form_screen.dart';

extension _LoanFormActions on _LoanFormScreenState {
  String _fmtInput(double v) =>
      v == v.truncateToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);

  void _syncRemainingIfUntouched() {
    if (!_remainingTouched && _type != LoanType.creditCard) {
      _remainingCtrl.text = _principalCtrl.text;
    }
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
    _updateState(() {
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
      _updateState(() => _currency = selected);
    }
  }

  Future<void> _pickDate({required bool isGraceEnd}) async {
    final initial = isGraceEnd ? (_graceEndDate ?? DateTime.now()) : _startDate;
    final picked = await showAppDatePicker(
      context: context,
      initialDate: initial,
      lastDate: DateTime(DateTime.now().year + 40, 12, 31),
    );
    if (picked != null && mounted) {
      _updateState(() {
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
      _updateState(() {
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
      _updateState(() => _walletId = selected.id);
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
    _updateState(() {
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

    _updateState(() => _isSaving = true);
    AppHaptics.medium();
    final savedId = await ref
        .read(loanNotifierProvider.notifier)
        .saveLoan(loan);
    if (!mounted) return;
    _updateState(() => _isSaving = false);
    if (savedId != null) {
      _popSuccess();
    }
  }
}
