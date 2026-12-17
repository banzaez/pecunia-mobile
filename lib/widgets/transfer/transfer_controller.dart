import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/util/amount_expression_parser.dart';
import 'package:pecunia/util/exchange_rate_format.dart';
import 'package:pecunia/util/sheet_save.dart';
import 'package:pecunia/widgets/fields/number_field.dart';

/// ChangeNotifier for the transfer form fields and validation.
class TransferController extends ChangeNotifier {
  final NumberEditingController amount = NumberEditingController();
  final NumberEditingController exchangeRate = NumberEditingController();
  final NumberEditingController total = NumberEditingController();

  bool differentCurrencies = false;
  bool enableDone = false;
  bool divisionSign = false;
  bool hasWalletError = false;
  bool _isUpdating = false;

  final double? Function(String fromCode, String toCode)? rateResolver;

  Wallet? _from;
  Wallet? get from => _from;
  set from(Wallet? wallet) {
    _from = wallet;
    changeWallet();
  }

  Wallet? _to;
  Wallet? get to => _to;
  set to(Wallet? wallet) {
    _to = wallet;
    changeWallet();
  }

  TransferController({
    Wallet? initialFrom,
    Wallet? initialTo,
    this.rateResolver,
  }) {
    _from = initialFrom;
    _to = initialTo;
    amount.addListener(_onAmountChanged);
    exchangeRate.addListener(_onAmountChanged);
    total.addListener(_onTotalChanged);
    if (_from != null || _to != null) {
      changeWallet();
    }
  }

  @override
  void dispose() {
    amount.removeListener(_onAmountChanged);
    exchangeRate.removeListener(_onAmountChanged);
    total.removeListener(_onTotalChanged);
    amount.dispose();
    exchangeRate.dispose();
    total.dispose();
    super.dispose();
  }

  // ----------CHANGES---------------------------------------------------------------------------

  void swapWallets() {
    final prevFrom = _from;
    _from = _to;
    _to = prevFrom;
    changeWallet();
  }

  /// Pre-fills an existing transfer pair: [amountValue] is the outgoing leg,
  /// [totalValue] the incoming leg; the exchange rate is implied from them.
  void prefillTransfer({
    required double amountValue,
    required double totalValue,
  }) {
    _isUpdating = true;
    try {
      amount.text = AmountExpressionParser.formatResult(amountValue);
      total.text = AmountExpressionParser.formatResult(totalValue);
      if (differentCurrencies && amountValue > 0 && totalValue > 0) {
        final implied = divisionSign
            ? amountValue / totalValue
            : totalValue / amountValue;
        if (implied.isFinite && implied > 0) {
          _setExchangeRate(implied);
        }
      }
      checkEnableDone();
    } finally {
      _isUpdating = false;
    }
    notifyListeners();
  }

  void toggleDivisionSign() {
    divisionSign = !divisionSign;
    final currentRate = exchangeRate.number.toDouble();
    if (currentRate > 0 && currentRate.isFinite) {
      _isUpdating = true;
      try {
        _setExchangeRate(1.0 / currentRate);
      } finally {
        _isUpdating = false;
      }
    }
    changeAmount();
  }

  static double _formatExchangeRate(double value) {
    if (!value.isFinite || value <= 0) return 1.0;
    final decimals = value >= 0.01 ? 5 : 8;
    final rounded = double.tryParse(value.toStringAsFixed(decimals));
    if (rounded != null && rounded.isFinite && rounded > 0) return rounded;
    return value;
  }

  void _setExchangeRate(double value) {
    final formatted = formatExchangeRateInput(_formatExchangeRate(value));
    if (formatted.isEmpty) {
      exchangeRate.clear();
    } else {
      exchangeRate.text = formatted;
    }
  }

  void changeWallet() {
    _isUpdating = true;
    try {
      final fromCode = _from?.currency?.code;
      final toCode = _to?.currency?.code;
      differentCurrencies = _from != null && _to != null && fromCode != toCode;
      hasWalletError = _from != null && _to != null && _from?.id == _to?.id;

      var resolvedRate = 1.0;
      if (differentCurrencies &&
          rateResolver != null &&
          fromCode != null &&
          toCode != null) {
        final rawRate = rateResolver!(fromCode, toCode);
        if (rawRate != null && rawRate.isFinite && rawRate > 0) {
          resolvedRate = divisionSign ? (1.0 / rawRate) : rawRate;
        }
      }
      _setExchangeRate(resolvedRate);

      if (differentCurrencies) {
        if (amount.number <= 0 && total.number > 0) {
          amount.number = total.number;
        }
        _recalculateTotalFromAmount();
      } else {
        amount.number = total.number;
      }

      checkEnableDone();
    } finally {
      _isUpdating = false;
    }
    notifyListeners();
  }

  void _onAmountChanged() {
    if (_isUpdating) return;
    changeAmount();
  }

  void _recalculateTotalFromAmount() {
    final rate = exchangeRate.number;
    final raw = divisionSign
        ? (rate == 0 ? 0.0 : amount.number / rate)
        : amount.number * rate;
    total.number = double.tryParse(raw.toStringAsFixed(2)) ?? 0;
  }

  void changeAmount() {
    if (!differentCurrencies) return;

    _isUpdating = true;
    try {
      _recalculateTotalFromAmount();
      checkEnableDone();
    } finally {
      _isUpdating = false;
    }
    notifyListeners();
  }

  void _onTotalChanged() {
    if (_isUpdating) return;
    changeTotal();
  }

  void changeTotal() {
    _isUpdating = true;
    try {
      if (!differentCurrencies) {
        amount.number = total.number;
      } else if (amount.number > 0 && total.number > 0) {
        final implied = divisionSign
            ? (amount.number / total.number)
            : (total.number / amount.number);
        if (implied.isFinite && implied > 0) {
          _setExchangeRate(implied);
        }
      }
      checkEnableDone();
    } finally {
      _isUpdating = false;
    }
    notifyListeners();
  }

  void checkEnableDone() {
    enableDone = isOk();
  }

  /// Multiplier converting the outgoing amount into the incoming amount.
  double get effectiveRate {
    final rawRate = exchangeRate.number.toDouble();
    return divisionSign && rawRate > 0 ? (1.0 / rawRate) : rawRate;
  }

  // ----------IS OK-----------------------------------------------------------------------------

  bool isOk() {
    if (_from == null || _to == null) return false;
    if (hasWalletError) return false;
    if (amount.number <= 0) return false;
    if (differentCurrencies && exchangeRate.number <= 0) return false;
    if (total.number <= 0) return false;
    return true;
  }
}

/// Persists a new transfer pair (debit from [ctrl.from], credit to [ctrl.to])
/// and pops the route on success.
Future<void> persistTransfer({
  required BuildContext context,
  required WidgetRef ref,
  required TransferController ctrl,
  required AppLocalizations l10n,
  DateTime? createdAt,
  String? customDescription,
}) async {
  if (!ctrl.isOk()) return;

  final from = ctrl.from;
  final to = ctrl.to;
  if (from == null || to == null) return;

  final description = buildTransferDescription(
    l10n: l10n,
    from: from,
    to: to,
    differentCurrencies: ctrl.differentCurrencies,
    effectiveRate: ctrl.effectiveRate,
    customDescription: customDescription,
  );

  final fromTransaction = Transaction.empty().copyWith(
    walletId: from.id,
    category: FinanceCategories.transfer,
    description: description,
    amount: -ctrl.amount.number.toDouble(),
    createdAt: createdAt,
  );

  final toTransaction = Transaction.empty().copyWith(
    walletId: to.id,
    category: FinanceCategories.transfer,
    description: description,
    amount: ctrl.total.number.toDouble(),
    createdAt: createdAt,
  );

  await saveSheetAndPop(
    context: context,
    validate: () => true,
    applyChanges: () {},
    persist: () => ref
        .read(transactionNotifierProvider.notifier)
        .addTransferSQL(fromTransaction, toTransaction),
    hasError: () => ref.read(transactionNotifierProvider).error != null,
    popResult: true,
  );
}

/// Description stored on both transfer legs: the custom text when provided,
/// otherwise an auto-generated label for the wallets and effective rate.
String buildTransferDescription({
  required AppLocalizations l10n,
  required Wallet from,
  required Wallet to,
  required bool differentCurrencies,
  required double effectiveRate,
  String? customDescription,
}) {
  final trimmed = customDescription?.trim() ?? '';
  if (trimmed.isNotEmpty) return trimmed;
  if (!differentCurrencies) {
    return l10n.transferDescriptionSameCurrency(from.name, to.name);
  }
  return l10n.transferDescription(
    from.name,
    to.name,
    formatExchangeRate(effectiveRate),
  );
}
