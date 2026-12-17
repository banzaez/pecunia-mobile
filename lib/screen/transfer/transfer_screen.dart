import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/currency_rate_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/screen/transfer/transfer_arguments.dart';
import 'package:pecunia/screen/transfer/widgets/transfer_exchange_rate_row.dart';
import 'package:pecunia/screen/transfer/widgets/transfer_wallet_card.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:pecunia/util/transaction_undo_helper.dart';
import 'package:pecunia/widgets/app_date_picker.dart';
import 'package:pecunia/widgets/dialogs/confirm_delete_dialog.dart';
import 'package:pecunia/widgets/fields/number_field.dart';
import 'package:pecunia/widgets/text_error.dart';
import 'package:pecunia/widgets/transfer/transfer_controller.dart';
import 'package:pecunia/widgets/transfer/transfer_sheet.dart';

class TransferScreen extends ConsumerStatefulWidget {
  const TransferScreen({super.key, this.args});

  /// When set, the screen edits an existing transfer pair instead of
  /// creating a new one.
  final TransferArguments? args;

  @override
  ConsumerState<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends ConsumerState<TransferScreen> {
  late TransferController _ctrl;
  final TextEditingController _descriptionCtrl = TextEditingController();
  DateTime _transferDate = DateTime.now();
  Map<int, double> _balances = {};
  var _isSaving = false;
  var _descriptionPrefilled = false;

  @override
  void initState() {
    super.initState();
    final args = widget.args;
    final wallets = ref.read(walletNotifierProvider).wallets;
    final Wallet? initialFrom;
    final Wallet? initialTo;
    if (args != null) {
      initialFrom = wallets
          .where((w) => w.id == args.from.walletId)
          .firstOrNull;
      initialTo = wallets.where((w) => w.id == args.to.walletId).firstOrNull;
      _transferDate = args.from.createdAt;
    } else {
      final activeWalletId = ref.read(transactionNotifierProvider).walletId;
      initialFrom = wallets
          .where((w) => w.id == activeWalletId)
          .firstOrNull;
      initialTo = wallets.length == 2
          ? wallets.where((w) => w.id != activeWalletId).firstOrNull
          : null;
    }

    _ctrl = TransferController(
      initialFrom: initialFrom,
      initialTo: initialTo,
      rateResolver: (fromCode, toCode) => ref
          .read(currencyRateNotifierProvider.notifier)
          .rateToBase(fromCode, toCode),
    );
    if (args != null) {
      _ctrl.prefillTransfer(
        amountValue: args.from.amount.abs(),
        totalValue: args.to.amount.abs(),
      );
    }
    _loadBalances(wallets);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = widget.args;
    if (args == null || _descriptionPrefilled) return;
    _descriptionPrefilled = true;
    final l10n = AppLocalizations.of(context);
    final wallets = ref.read(walletNotifierProvider).wallets;
    final fromWallet = wallets
        .where((w) => w.id == args.from.walletId)
        .firstOrNull;
    final toWallet = wallets.where((w) => w.id == args.to.walletId).firstOrNull;
    if (fromWallet == null || toWallet == null) {
      _descriptionCtrl.text = args.from.description;
      return;
    }
    // Keep the field empty when the stored description is the auto-generated
    // one, so changing wallets/rate regenerates it on save.
    final autoDescription = buildTransferDescription(
      l10n: l10n,
      from: fromWallet,
      to: toWallet,
      differentCurrencies:
          fromWallet.currency?.code != toWallet.currency?.code,
      effectiveRate: args.from.amount.abs() > 0
          ? args.to.amount.abs() / args.from.amount.abs()
          : 1.0,
    );
    if (args.from.description != autoDescription) {
      _descriptionCtrl.text = args.from.description;
    }
  }

  Future<void> _loadBalances(List<Wallet> wallets) async {
    final sql = ref.read(sqlProviderProvider);
    final futureDate = DateTime.now().add(const Duration(days: 36500));
    final byWallet = await sql.transactions.selectAllBalancesBefore(futureDate);
    final result = {
      for (final w in wallets) w.id: byWallet[w.id] ?? 0.0,
    };
    if (mounted) {
      setState(() => _balances = result);
    }
  }

  @override
  void dispose() {
    _descriptionCtrl.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showAppDatePicker(
      context: context,
      initialDate: _transferDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 5, 12, 31),
    );
    if (picked != null && mounted) {
      setState(() {
        _transferDate = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _transferDate.hour,
          _transferDate.minute,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final titleColor = AppColors.onSurface(context);
    final accent = AppColors.incomeOnSurface(context);

    return ListenableBuilder(
      listenable: _ctrl,
      builder: (context, _) {
        final fromBalance =
            _ctrl.from != null ? _balances[_ctrl.from!.id] : null;
        final toBalance = _ctrl.to != null ? _balances[_ctrl.to!.id] : null;

        return Scaffold(
          resizeToAvoidBottomInset: true,
          backgroundColor: AppColors.surface(context),
          body: SafeArea(
            child: Column(
              children: [
                // Header (40x40 close left, centered titleLg, 40x40 spacer right)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: [
                      Material(
                        color: AppColors.surfaceContainerLowest(context),
                        shape: CircleBorder(
                          side: BorderSide(
                            color: AppColors.outlineVariant(context),
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => context.pop(),
                          child: SizedBox(
                            width: 40,
                            height: 40,
                            child: Icon(
                              Icons.close_rounded,
                              size: 20,
                              color: titleColor,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          l10n.transferTitle,
                          textAlign: TextAlign.center,
                          style: AppTextStyle.titleLg(color: titleColor),
                        ),
                      ),
                      if (widget.args != null)
                        Material(
                          color: AppColors.surfaceContainerLowest(context),
                          shape: CircleBorder(
                            side: BorderSide(
                              color: AppColors.outlineVariant(context),
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: _deleteTransfer,
                            child: SizedBox(
                              width: 40,
                              height: 40,
                              child: Icon(
                                Icons.delete_outline_rounded,
                                size: 20,
                                color: AppColors.expenseAccent(context),
                              ),
                            ),
                          ),
                        )
                      else
                        const SizedBox(width: 40, height: 40),
                    ],
                  ),
                ),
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
                          _WalletDirectionSection(
                            controller: _ctrl,
                            fromBalance: fromBalance,
                            toBalance: toBalance,
                          ),
                          if (_ctrl.hasWalletError) ...[
                            const SizedBox(height: 8),
                            TextError(text: l10n.transferErrorWallet),
                          ],
                          AppSpaces.v16,
                          _HeroTransferAmountSection(
                            controller: _ctrl,
                            fromBalance: fromBalance,
                            onDone: () => _onDone(context, l10n),
                          ),
                          AppSpaces.v16,
                          // Date & Description grouped card
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainerLowest(context),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.outlineVariant(context),
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              children: [
                                InkWell(
                                  onTap: _pickDate,
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.calendar_today_rounded,
                                          size: 20,
                                          color: accent,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            _transferDate.toRelativeDateLabel(
                                              l10n,
                                              locale,
                                            ),
                                            style: AppTextStyle.titleMd(
                                              color: titleColor,
                                            ),
                                          ),
                                        ),
                                        Icon(
                                          Icons.chevron_right_rounded,
                                          size: 20,
                                          color: AppColors.onSurfaceVariant(
                                            context,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                Divider(
                                  height: 1,
                                  thickness: 1,
                                  color: AppColors.outlineVariant(context),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  child: TextField(
                                    controller: _descriptionCtrl,
                                    minLines: 1,
                                    maxLines: 2,
                                    textInputAction: TextInputAction.done,
                                    style: AppTextStyle.bodyMd(
                                      color: titleColor,
                                    ),
                                    decoration: InputDecoration(
                                      labelText: l10n.settingTranDescription,
                                      labelStyle: AppTextStyle.bodySm(
                                        color: AppColors.onSurfaceVariant(
                                          context,
                                        ),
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
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: AppColors.surface(context).withValues(alpha: 0.95),
              border: Border(
                top: BorderSide(color: AppColors.outlineVariant(context)),
              ),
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
                      backgroundColor: accent,
                      foregroundColor: AppColors.onIncome,
                      elevation: 0,
                      shape: const StadiumBorder(),
                    ),
                    onPressed: (_ctrl.enableDone && !_isSaving)
                        ? () => _onDone(context, l10n)
                        : null,
                    icon: const Icon(Icons.swap_horiz_rounded, size: 20),
                    label: Text(
                      l10n.transferDone,
                      style: AppTextStyle.text16w600(color: AppColors.onIncome),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _onDone(BuildContext context, AppLocalizations l10n) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      final args = widget.args;
      if (args == null) {
        await persistTransfer(
          context: context,
          ref: ref,
          ctrl: _ctrl,
          l10n: l10n,
          createdAt: _transferDate,
          customDescription: _descriptionCtrl.text,
        );
        return;
      }
      if (!_ctrl.isOk()) return;
      final from = _ctrl.from;
      final to = _ctrl.to;
      if (from == null || to == null) return;
      final description = buildTransferDescription(
        l10n: l10n,
        from: from,
        to: to,
        differentCurrencies: _ctrl.differentCurrencies,
        effectiveRate: _ctrl.effectiveRate,
        customDescription: _descriptionCtrl.text,
      );
      final updatedFrom = args.from.copyWith(
        walletId: from.id,
        amount: -_ctrl.amount.number.toDouble(),
        createdAt: _transferDate,
        description: description,
      );
      final updatedTo = args.to.copyWith(
        walletId: to.id,
        amount: _ctrl.total.number.toDouble(),
        createdAt: _transferDate,
        description: description,
      );
      await ref
          .read(transactionNotifierProvider.notifier)
          .updateTransferSQL(updatedFrom, updatedTo);
      if (!context.mounted) return;
      if (ref.read(transactionNotifierProvider).error == null) {
        context.pop(true);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _deleteTransfer() async {
    final args = widget.args;
    if (args == null) return;
    final confirmed = await showConfirmDeleteDialog(context);
    if (!confirmed || !mounted) return;
    AppHaptics.medium();
    final deleted = await ref
        .read(transactionNotifierProvider.notifier)
        .deleteSQL(args.from.id);
    if (!mounted) return;
    if (ref.read(transactionNotifierProvider).error == null) {
      showTransactionUndoSnackBar(
        context,
        ref,
        deleted.isNotEmpty ? deleted : [args.from, args.to],
      );
      context.pop(true);
    }
  }
}

class _WalletDirectionSection extends StatelessWidget {
  const _WalletDirectionSection({
    required this.controller,
    required this.fromBalance,
    required this.toBalance,
  });

  final TransferController controller;
  final double? fromBalance;
  final double? toBalance;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Stack(
      alignment: Alignment.center,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TransferWalletDirectionCard(
              label: l10n.from,
              wallet: controller.from,
              balance: fromBalance,
              emptyLabel: l10n.walletFieldEmpty,
              icon: Icons.credit_card_rounded,
              iconBg: AppColors.expenseContainerColor(context),
              iconColor: AppColors.onExpenseContainerColor(context),
              onChanged: (value) {
                AppHaptics.selection();
                controller.from = value;
              },
            ),
            const SizedBox(height: 10),
            TransferWalletDirectionCard(
              label: l10n.to,
              wallet: controller.to,
              balance: toBalance,
              emptyLabel: l10n.walletFieldEmpty,
              icon: Icons.savings_rounded,
              iconBg: AppColors.incomeContainerColor(context),
              iconColor: AppColors.onIncomeContainerColor(context),
              onChanged: (value) {
                AppHaptics.selection();
                controller.to = value;
              },
            ),
          ],
        ),
        Material(
          color: AppColors.surfaceContainerLowest(context),
          shape: CircleBorder(
            side: BorderSide(color: AppColors.outlineVariant(context)),
          ),
          elevation: 1,
          shadowColor: Colors.black.withValues(alpha: 0.08),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              AppHaptics.selection();
              controller.swapWallets();
            },
            child: Tooltip(
              message: l10n.swapWallets,
              child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(
                  Icons.swap_vert_rounded,
                  size: 20,
                  color: AppColors.incomeOnSurface(context),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroTransferAmountSection extends StatelessWidget {
  const _HeroTransferAmountSection({
    required this.controller,
    required this.fromBalance,
    required this.onDone,
  });

  final TransferController controller;
  final double? fromBalance;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface = AppColors.onSurface(context);
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);
    final singleCurrencySymbol =
        controller.to?.currency?.symbol ?? controller.from?.currency?.symbol;
    final activeController =
        controller.differentCurrencies ? controller.amount : controller.total;

    final quickAmounts = <double>[500, 1000, 5000, 10000];
    final sym = controller.from?.currency?.symbol ?? singleCurrencySymbol ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.outlineVariant(context)),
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
          child: controller.differentCurrencies
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    NumberField(
                      autofocus: true,
                      controller: controller.amount,
                      labelText:
                          '${l10n.from}: ${controller.from?.currency?.code ?? l10n.transferAmount}',
                      suffixText: controller.from?.currency?.symbol,
                      textInputAction: TextInputAction.next,
                    ),
                    AppSpaces.v12,
                    TransferExchangeRateRow(controller: controller),
                    AppSpaces.v12,
                    NumberField(
                      controller: controller.total,
                      labelText:
                          '${l10n.to}: ${controller.to?.currency?.code ?? l10n.transferTotal}',
                      suffixText: controller.to?.currency?.symbol,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) {
                        if (controller.enableDone) onDone();
                      },
                    ),
                  ],
                )
              : Column(
                  children: [
                    Text(
                      l10n.transferAmount,
                      style: AppTextStyle.bodySm(color: onSurfaceVariant),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: IntrinsicWidth(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minWidth: 84),
                              child: Semantics(
                                label: l10n.transferAmount,
                                child: TextField(
                                  controller: controller.total,
                                  autofocus: true,
                                  textAlign: TextAlign.center,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                        decimal: true,
                                      ),
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                      RegExp(r'[0-9.,]'),
                                    ),
                                  ],
                                  textInputAction: TextInputAction.done,
                                  onSubmitted: (_) {
                                    if (controller.enableDone) onDone();
                                  },
                                  style: AppTextStyle.displayLgMobile(
                                    color: onSurface,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: '0',
                                    hintStyle: AppTextStyle.displayLgMobile(
                                      color: onSurfaceVariant.withValues(
                                        alpha: 0.4,
                                      ),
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
                            ),
                          ),
                        ),
                        if (singleCurrencySymbol != null &&
                            singleCurrencySymbol.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Text(
                            singleCurrencySymbol,
                            style: AppTextStyle.headlineMd(
                              color: onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (final amt in quickAmounts) ...[
                _QuickAmountChip(
                  label: sym.isEmpty
                      ? amt.formatSumCustom(roundUp: true)
                      : '${amt.formatSumCustom(roundUp: true)} $sym',
                  onTap: () {
                    AppHaptics.selection();
                    activeController.number = amt;
                  },
                ),
                const SizedBox(width: 8),
              ],
              if (fromBalance != null && fromBalance! > 0)
                _QuickAmountChip(
                  label: sym.isEmpty
                      ? fromBalance!.formatSumCustom(roundUp: false)
                      : '${fromBalance!.formatSumCustom(roundUp: false)} $sym',
                  isAccent: true,
                  onTap: () {
                    AppHaptics.selection();
                    activeController.number = fromBalance!;
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickAmountChip extends StatelessWidget {
  const _QuickAmountChip({
    required this.label,
    required this.onTap,
    this.isAccent = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool isAccent;

  @override
  Widget build(BuildContext context) {
    final bg = isAccent
        ? AppColors.surfaceContainerLow(context)
        : AppColors.surfaceContainerLowest(context);
    final fg = isAccent
        ? AppColors.incomeOnSurface(context)
        : AppColors.onSurface(context);

    return Material(
      color: bg,
      shape: StadiumBorder(
        side: BorderSide(color: AppColors.outlineVariant(context)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Center(
            child: Text(
              label,
              style: AppTextStyle.labelMd(color: fg),
            ),
          ),
        ),
      ),
    );
  }
}
