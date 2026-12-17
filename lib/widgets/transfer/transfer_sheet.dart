import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/currency_rate_notifier.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/styles/app_border_style.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/util/exchange_rate_format.dart';
import 'package:pecunia/util/sheet_save.dart';
import 'package:pecunia/widgets/app_bottom_sheet.dart';
import 'package:pecunia/widgets/fields/number_field.dart';
import 'package:pecunia/widgets/fields/wallet_field.dart';
import 'package:pecunia/widgets/text_error.dart';
import 'package:pecunia/widgets/transfer/transfer_controller.dart';

class TransferSheet extends ConsumerStatefulWidget {
  const TransferSheet({super.key});

  @override
  ConsumerState<TransferSheet> createState() => _TransferSheetState();
}

class _TransferSheetState extends ConsumerState<TransferSheet> {
  late TransferController _ctrl;
  var _isSaving = false;

  @override
  void initState() {
    super.initState();
    final activeWalletId = ref.read(transactionNotifierProvider).walletId;
    final wallets = ref.read(walletNotifierProvider).wallets;
    final initialFrom = wallets
        .where((w) => w.id == activeWalletId)
        .firstOrNull;
    final initialTo = wallets.length == 2
        ? wallets.where((w) => w.id != activeWalletId).firstOrNull
        : null;

    _ctrl = TransferController(
      initialFrom: initialFrom,
      initialTo: initialTo,
      rateResolver: (fromCode, toCode) => ref
          .read(currencyRateNotifierProvider.notifier)
          .rateToBase(fromCode, toCode),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: _ctrl,
      builder: (_, _) {
        return BottomSheetScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.transferTitle,
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              AppSpaces.v16,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TransferFormFields(
                  controller: _ctrl,
                  onDone: () => _onDone(context, l10n),
                ),
              ),
              AppSpaces.v24,
              BottomSheetActionRow(
                action: ElevatedButton(
                  onPressed: (_ctrl.enableDone && !_isSaving)
                      ? () => _onDone(context, l10n)
                      : null,
                  child: Text(l10n.transferDone),
                ),
              ),
              AppSpaces.v16,
            ],
          ),
        );
      },
    );
  }

  Future<void> _onDone(BuildContext context, AppLocalizations l10n) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      await persistTransfer(
        context: context,
        ref: ref,
        ctrl: _ctrl,
        l10n: l10n,
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }
}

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

class TransferFormFields extends StatelessWidget {
  const TransferFormFields({
    super.key,
    required this.controller,
    required this.onDone,
  });

  final TransferController controller;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final walletError =
        controller.hasWalletError ? l10n.transferErrorWallet : null;
    final singleCurrencySymbol =
        controller.to?.currency?.symbol ?? controller.from?.currency?.symbol;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.from,
          style: AppTextStyle.text12w600(
            color: AppColors.neutralSecondary(context),
          ),
        ),
        const SizedBox(height: 6),
        WalletField(
          onChanged: (value) => controller.from = value,
          initValue: controller.from,
        ),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: IconButton(
              onPressed: controller.swapWallets,
              tooltip: l10n.swapWallets,
              icon: const Icon(Icons.swap_vert_rounded),
              constraints: const BoxConstraints(
                minWidth: 48,
                minHeight: 48,
              ),
            ),
          ),
        ),
        Text(
          l10n.to,
          style: AppTextStyle.text12w600(
            color: AppColors.neutralSecondary(context),
          ),
        ),
        const SizedBox(height: 6),
        WalletField(
          onChanged: (value) => controller.to = value,
          initValue: controller.to,
        ),
        if (walletError != null) ...[
          const SizedBox(height: 8),
          TextError(text: walletError),
        ],
        AppSpaces.v16,
        if (controller.differentCurrencies) ...[
          NumberField(
            autofocus: true,
            controller: controller.amount,
            labelText:
                '${l10n.from}: ${controller.from?.currency?.code ?? l10n.transferAmount}',
            suffixText: controller.from?.currency?.symbol,
            textInputAction: TextInputAction.next,
          ),
          AppSpaces.v12,
          _TransferExchangeRateSection(controller: controller),
          AppSpaces.v12,
        ],
        NumberField(
          autofocus: !controller.differentCurrencies,
          controller: controller.total,
          labelText: controller.differentCurrencies
              ? '${l10n.to}: ${controller.to?.currency?.code ?? l10n.transferTotal}'
              : l10n.transferAmount,
          suffixText: controller.differentCurrencies
              ? controller.to?.currency?.symbol
              : singleCurrencySymbol,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) {
            if (controller.enableDone) onDone();
          },
        ),
      ],
    );
  }
}

class _TransferExchangeRateSection extends StatelessWidget {
  const _TransferExchangeRateSection({required this.controller});

  final TransferController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final fromCode = controller.from?.currency?.code ?? '';
    final toCode = controller.to?.currency?.code ?? '';
    final rateValue = controller.exchangeRate.number.toDouble();
    final rateStr = rateValue > 0 ? formatExchangeRate(rateValue) : '?';
    final formula = controller.divisionSign
        ? '1 $toCode = $rateStr $fromCode'
        : '1 $fromCode = $rateStr $toCode';
    final brightness = Theme.of(context).brightness;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                formula,
                style: AppTextStyle.text12w600(
                  color: AppColors.accentOnSurface(context),
                ),
              ),
            ),
            Semantics(
              button: true,
              label: l10n.transferRateDirection,
              child: Tooltip(
                message: l10n.transferRateDirection,
                child: Material(
                  color: AppBorderStyle.fillColor(brightness),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppBorderStyle.borderRadius,
                    side: BorderSide(
                      color: AppBorderStyle.borderColor(brightness),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: controller.toggleDivisionSign,
                    child: const SizedBox(
                      width: 44,
                      height: 36,
                      child: Icon(Icons.sync_alt_rounded, size: 18),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        NumberField(
          controller: controller.exchangeRate,
          decimal: 8,
          enabled: controller.differentCurrencies,
          labelText: l10n.transferExchangeRate,
          prefixText: controller.divisionSign ? '÷ ' : '× ',
          textInputAction: TextInputAction.next,
        ),
      ],
    );
  }
}
