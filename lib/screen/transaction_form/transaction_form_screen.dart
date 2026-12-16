import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/recurring_rule.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/budget_notifier.dart';
import 'package:pecunia/providers/recurring_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/transaction_form/transaction_form_arguments.dart';
import 'package:pecunia/screen/transaction_form/widgets/hero_amount_field.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/amount_expression_parser.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/util/budget_alert_helper.dart';
import 'package:pecunia/util/category_icon_helper.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/util/sheet_save.dart';
import 'package:pecunia/util/transaction_undo_helper.dart';
import 'package:pecunia/widgets/app_bottom_sheet.dart';
import 'package:pecunia/widgets/app_date_picker.dart';
import 'package:pecunia/widgets/dialogs/confirm_delete_dialog.dart';
import 'package:pecunia/widgets/setting_transaction/category_grid_picker.dart';
import 'package:pecunia/widgets/setting_transaction/setting_transaction_controller.dart';
import 'package:pecunia/widgets/wallet_item.dart';

/// Shows the redesigned New/Edit Transaction form as a modal bottom sheet.
Future<bool?> showTransactionFormSheet(
  BuildContext context, {
  required TransactionType type,
  Transaction? transaction,
}) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return showModalBottomSheet<bool>(
    context: context,
    backgroundColor: AppColors.sheetBackground(context),
    barrierColor: isDark ? Colors.black.withValues(alpha: 0.7) : Colors.black54,
    shape: RoundedRectangleBorder(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      side: BorderSide(color: AppColors.cardBorder(context)),
    ),
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: true,
    builder: (sheetContext) {
      final mediaQuery = MediaQuery.of(sheetContext);
      final bottomInset = mediaQuery.viewInsets.bottom;
      final maxHeight = mediaQuery.size.height * 0.9 - bottomInset;

      return Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: maxHeight.clamp(240, double.infinity),
          ),
          child: TransactionFormContent(
            args: TransactionFormArguments(
              type: type,
              transaction: transaction,
            ),
            isSheet: true,
          ),
        ),
      );
    },
  );
}

class TransactionFormScreen extends StatelessWidget {
  const TransactionFormScreen({super.key, required this.args});

  final TransactionFormArguments args;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: AppColors.surface(context),
      body: SafeArea(
        child: TransactionFormContent(args: args, isSheet: false),
      ),
    );
  }
}

class TransactionFormContent extends ConsumerStatefulWidget {
  const TransactionFormContent({
    super.key,
    required this.args,
    required this.isSheet,
  });

  final TransactionFormArguments args;
  final bool isSheet;

  @override
  ConsumerState<TransactionFormContent> createState() =>
      _TransactionFormContentState();
}

class _TransactionFormContentState
    extends ConsumerState<TransactionFormContent> {
  late SettingTransactionController _ctrl;
  final FocusNode _amountFocus = FocusNode();
  final FocusNode _descriptionFocus = FocusNode();
  var _isSaving = false;

  @override
  void initState() {
    super.initState();
    _ctrl = SettingTransactionController(
      type: widget.args.type,
      transaction: widget.args.transaction,
      defaultWalletId: ref.read(transactionNotifierProvider).walletId,
    );
    final isNew = (widget.args.transaction?.id ?? 0) == 0;
    if (isNew && widget.isSheet) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final animation = ModalRoute.of(context)?.animation;
        if (animation == null || animation.isCompleted) {
          _amountFocus.requestFocus();
          return;
        }
        void onStatus(AnimationStatus status) {
          if (status == AnimationStatus.completed) {
            animation.removeStatusListener(onStatus);
            if (mounted) _amountFocus.requestFocus();
          }
        }
        animation.addStatusListener(onStatus);
      });
    }
  }

  @override
  void dispose() {
    _amountFocus.dispose();
    _descriptionFocus.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  Color _accentColor(BuildContext context) =>
      _ctrl.type == TransactionType.income
      ? AppColors.incomeOnSurface(context)
      : AppColors.expenseAccent(context);

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final firstDate = DateTime(2000);
    final lastDate = DateTime(now.year + 5, 12, 31);
    var initial = DateTime(_ctrl.datetime.year, _ctrl.datetime.month, _ctrl.datetime.day);
    if (initial.isBefore(firstDate)) initial = firstDate;
    if (initial.isAfter(lastDate)) initial = lastDate;
    final picked = await showAppDatePicker(
      context: context,
      initialDate: initial,
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked != null && mounted) {
      _ctrl.setDatePreservingTime(picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_ctrl.datetime),
    );
    if (picked != null && mounted) {
      final dt = _ctrl.datetime;
      _ctrl.setDatetime(
        DateTime(dt.year, dt.month, dt.day, picked.hour, picked.minute),
      );
    }
  }

  void _close([bool? result]) {
    if (widget.isSheet) {
      Navigator.of(context).pop(result);
    } else {
      context.pop(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final isEditing = _ctrl.transaction.id != 0;
    final title = isEditing ? l10n.settingTranTitle : l10n.settingTranTitleNew;

    final wallets = ref.watch(walletNotifierProvider.select((s) => s.wallets));
    final systemBottom = MediaQuery.paddingOf(context).bottom;

    return ListenableBuilder(
      listenable: _ctrl,
      builder: (context, _) {
        final activeWallet =
            wallets.where((w) => w.id == _ctrl.walletId).firstOrNull ??
            wallets.firstOrNull;
        final currencySymbol = activeWallet?.currency?.symbol;
        final accent = _accentColor(context);
        final isExpense = _ctrl.type == TransactionType.expense;
        final titleColor = AppColors.onSurface(context);

        return Column(
          mainAxisSize: widget.isSheet ? MainAxisSize.min : MainAxisSize.max,
          children: [
            if (widget.isSheet) ...[
              const SizedBox(height: 10),
              const BottomSheetHandle(),
            ],
            // Header row (40x40 close left, centered titleLg, 40x40 delete right)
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
                      onTap: () => _close(),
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
                      title,
                      textAlign: TextAlign.center,
                      style: AppTextStyle.titleLg(color: titleColor),
                    ),
                  ),
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: isEditing
                        ? Material(
                            color: AppColors.surfaceContainerLowest(context),
                            shape: CircleBorder(
                              side: BorderSide(
                                color: AppColors.outlineVariant(context),
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: _delete,
                              child: Icon(
                                Icons.delete_outline_rounded,
                                size: 20,
                                color: AppColors.errorOnSurface(context),
                              ),
                            ),
                          )
                        : null,
                  ),
                ],
              ),
            ),
            // Scrollable form body
            Flexible(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => FocusScope.of(context).unfocus(),
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Expenses / Income / Transfer pill toggle
                      _TypeSegmentedControl(
                        value: _ctrl.type,
                        expenseLabel: l10n.settingTranExpenses,
                        incomeLabel: l10n.settingTranIncome,
                        transferLabel:
                            !isEditing && wallets.length > 1
                                ? l10n.rfcTransfer
                                : null,
                        onTransferTap: !isEditing && wallets.length > 1
                            ? () {
                                AppHaptics.selection();
                                if (widget.isSheet) {
                                  Navigator.of(context).pop();
                                  context.push(AppRoute.transfer.path);
                                } else {
                                  context.pushReplacement(
                                    AppRoute.transfer.path,
                                  );
                                }
                              }
                            : null,
                        onChanged: (value) {
                          AppHaptics.selection();
                          _ctrl.type = value;
                        },
                      ),
                      AppSpaces.v14,
                      // Hero Amount Field
                      HeroAmountField(
                        controller: _ctrl.amount,
                        focusNode: _amountFocus,
                        autofocus: !isEditing && !widget.isSheet,
                        isExpense: isExpense,
                        accentColor: accent,
                        currencySymbol: currencySymbol,
                        errorText: _ctrl.errorAmount,
                        onSubmitted: () => _descriptionFocus.requestFocus(),
                      ),
                      if (!isEditing)
                        _buildRecentPresets(
                          context,
                          l10n,
                          currencySymbol,
                          accent,
                        ),
                      AppSpaces.v16,
                      // Category section header + 4-column Category Grid
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            l10n.categoriesTitle,
                            style: AppTextStyle.labelMd(
                              color: AppColors.onSurfaceVariant(context),
                            ),
                          ),
                          if (_ctrl.category != null)
                            Text(
                              _ctrl.category!.localizedName(l10n),
                              style: AppTextStyle.labelMd(color: accent),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      CategoryGridPicker(
                        type: _ctrl.type,
                        selectedCategory: _ctrl.category,
                        selectedSubcategory: _ctrl.subcategory,
                        onCategoryChanged: (value) => _ctrl.category = value,
                        onSubcategoryChanged: (value) =>
                            _ctrl.subcategory = value,
                        errorText: _ctrl.errorCategory,
                      ),
                      AppSpaces.v14,
                      // Grouped Parameters Card (Date & Time, Wallet, Repeat)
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
                            IntrinsicHeight(
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _GroupedParamTile(
                                      icon: Icons.calendar_today_rounded,
                                      iconColor: accent,
                                      label: _ctrl.datetime.toRelativeDateLabel(
                                        l10n,
                                        locale,
                                      ),
                                      onTap: _pickDate,
                                    ),
                                  ),
                                  VerticalDivider(
                                    width: 1,
                                    thickness: 1,
                                    color: AppColors.outlineVariant(context),
                                  ),
                                  _GroupedParamTile(
                                    icon: Icons.access_time_rounded,
                                    iconColor: accent,
                                    label: _ctrl.datetime.formatHourMin,
                                    expandLabel: false,
                                    onTap: _pickTime,
                                  ),
                                ],
                              ),
                            ),
                            if (wallets.length > 1) ...[
                              Divider(
                                height: 1,
                                thickness: 1,
                                color: AppColors.outlineVariant(context),
                              ),
                              _GroupedParamTile(
                                icon: Icons.account_balance_wallet_outlined,
                                iconColor: accent,
                                label: activeWallet?.name ?? l10n.walletsTitle,
                                trailingIcon: Icons.chevron_right_rounded,
                                onTap: () => _pickWallet(wallets),
                              ),
                            ],
                            if (!isEditing) ...[
                              Divider(
                                height: 1,
                                thickness: 1,
                                color: AppColors.outlineVariant(context),
                              ),
                              _GroupedParamTile(
                                icon: Icons.repeat_rounded,
                                iconColor: accent,
                                label:
                                    '${l10n.tranRepeatLabel}: ${_repeatLabel(l10n, _ctrl.repeatFrequency)}',
                                trailingIcon: Icons.unfold_more_rounded,
                                onTap: () => _pickRepeat(l10n),
                              ),
                            ],
                          ],
                        ),
                      ),
                      AppSpaces.v10,
                      // Description outlined card
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLowest(context),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.outlineVariant(context),
                          ),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: TextField(
                          focusNode: _descriptionFocus,
                          controller: _ctrl.description,
                          minLines: 1,
                          maxLines: 3,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _save(),
                          style: AppTextStyle.bodyMd(color: titleColor),
                          decoration: InputDecoration(
                            labelText: l10n.settingTranDescription,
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
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Sticky Bottom Save CTA
            Container(
              decoration: BoxDecoration(
                color: AppColors.surface(context).withValues(alpha: 0.95),
                border: Border(
                  top: BorderSide(color: AppColors.outlineVariant(context)),
                ),
              ),
              padding: EdgeInsets.fromLTRB(
                16,
                12,
                16,
                widget.isSheet ? (systemBottom > 0 ? systemBottom : 16) : 14,
              ),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isExpense
                        ? AppColors.primary(context)
                        : AppColors.incomeOnSurface(context),
                    foregroundColor: isExpense
                        ? AppColors.onPrimary(context)
                        : AppColors.onIncome,
                    elevation: 0,
                    shape: const StadiumBorder(),
                  ),
                  onPressed: _save,
                  icon: const Icon(Icons.check_rounded, size: 20),
                  label: Text(
                    l10n.settingTranSave,
                    style: AppTextStyle.text16w600(color: Colors.white),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _pickWallet(List<Wallet> wallets) async {
    final l10n = AppLocalizations.of(context);
    final selected = await appBottomSheet<Wallet>(
      context,
      SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.currentWalletBottomTitle,
              style: AppTextStyle.text18w700().copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            AppSpaces.v16,
            for (final wallet in wallets)
              WalletItem(
                wallet: wallet,
                isEditing: false,
                isSelected: wallet.id == _ctrl.walletId,
                onTap: () => Navigator.of(context).pop(wallet),
              ),
            AppSpaces.v24,
          ],
        ),
      ),
    );
    if (selected != null && mounted) {
      AppHaptics.selection();
      _ctrl.setWalletId(selected.id);
    }
  }

  String _repeatLabel(AppLocalizations l10n, RecurringFrequency? freq) {
    switch (freq) {
      case null:
        return l10n.tranRepeatNone;
      case RecurringFrequency.weekly:
        return l10n.tranRepeatWeekly;
      case RecurringFrequency.monthly:
        return l10n.tranRepeatMonthly;
    }
  }

  Future<void> _pickRepeat(AppLocalizations l10n) async {
    final options = <(RecurringFrequency?, String)>[
      (null, l10n.tranRepeatNone),
      (RecurringFrequency.weekly, l10n.tranRepeatWeekly),
      (RecurringFrequency.monthly, l10n.tranRepeatMonthly),
    ];
    final picked = await appBottomSheet<(RecurringFrequency?,)>(
      context,
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.tranRepeatLabel,
              textAlign: TextAlign.center,
              style: AppTextStyle.text18w700().copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            AppSpaces.v16,
            for (final (freq, label) in options)
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                leading: Icon(
                  freq == null
                      ? Icons.block_rounded
                      : Icons.repeat_rounded,
                  color: _ctrl.repeatFrequency == freq
                      ? AppColors.brandAccent(context)
                      : AppColors.neutralSecondary(context),
                ),
                title: Text(label, style: AppTextStyle.text15w600()),
                trailing: _ctrl.repeatFrequency == freq
                    ? Icon(
                        Icons.check_rounded,
                        color: AppColors.brandAccent(context),
                      )
                    : null,
                onTap: () => Navigator.of(context).pop((freq,)),
              ),
          ],
        ),
      ),
    );
    if (picked != null && mounted) {
      AppHaptics.selection();
      _ctrl.repeatFrequency = picked.$1;
    }
  }

  Future<void> _delete() async {
    final confirmed = await showConfirmDeleteDialog(context);
    if (!confirmed || !mounted) return;
    final deleted = _ctrl.transaction;
    await ref
        .read(transactionNotifierProvider.notifier)
        .deleteSQL(deleted.id);
    if (!mounted) return;
    if (ref.read(transactionNotifierProvider).error == null) {
      showTransactionUndoSnackBar(
        context,
        ref,
        deleted,
        bottomMargin: widget.isSheet ? 108 : 16,
      );
      _close(true);
    }
  }

  Future<void> _save() async {
    if (_isSaving) return;
    _isSaving = true;
    try {
      final l10n = AppLocalizations.of(context);
      final messenger = ScaffoldMessenger.of(context);
      final errorColor = AppColors.errorOnSurface(context);
      final warningColor = AppColors.expenseAccent(context);
      final txNotifier = ref.read(transactionNotifierProvider.notifier);
      final recurringNotifier = ref.read(recurringNotifierProvider.notifier);
      final fallbackWalletId = ref.read(transactionNotifierProvider).walletId;
      final budgets = ref.read(budgetNotifierProvider);
      final sqlAnalytics = ref.read(sqlProviderProvider).analytics;
      AppHaptics.light();

      final isNew = _ctrl.transaction.id == 0;
      final repeatFreq = _ctrl.repeatFrequency;
      final updated = _ctrl.buildTransaction();

      final saved = await saveSheetAndPop(
        context: context,
        validate: () =>
            _ctrl.isOk(l10n.tranItemErrorAmount, l10n.tranItemErrorCategory),
        applyChanges: () {},
        persist: () async {
          final tx = _ctrl.buildTransaction();
          if (tx.id == 0) {
            await txNotifier.addSQL(tx);
          } else {
            await txNotifier.updateSQL(tx);
          }
        },
        hasError: () => ref.read(transactionNotifierProvider).error != null,
        popResult: true,
      );

      if (saved) {
        final walletId =
            updated.walletId != 0 ? updated.walletId : fallbackWalletId;
        final savedTx = updated.copyWith(walletId: walletId);

        if (isNew && repeatFreq != null && updated.category != null) {
          final rule = RecurringRule(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            walletId: walletId,
            amount: updated.amount,
            categoryId: updated.category!.id,
            subcategoryId: updated.subcategory?.id,
            description: updated.description,
            frequency: repeatFreq,
            nextRunDate: DateTime(
              updated.createdAt.year,
              updated.createdAt.month,
              updated.createdAt.day,
            ),
          );
          await recurringNotifier.addRule(
            rule.copyWith(nextRunDate: rule.advanceDate(rule.nextRunDate)),
          );
        }

        await checkAndShowBudgetAlert(
          messenger: messenger,
          l10n: l10n,
          budgets: budgets,
          sqlAnalytics: sqlAnalytics,
          transaction: savedTx,
          errorColor: errorColor,
          warningColor: warningColor,
          bottomMargin: widget.isSheet ? 108 : 16,
        );
      }
    } finally {
      _isSaving = false;
    }
  }

  Widget _buildRecentPresets(
    BuildContext context,
    AppLocalizations l10n,
    String? currencySymbol,
    Color accent,
  ) {
    final recent = ref.watch(
      transactionNotifierProvider.select((s) => s.transactions),
    );
    final seen = <String>{};
    final presets = <Transaction>[];
    for (final tx in recent) {
      if (tx.type != _ctrl.type || tx.category == null) continue;
      final key =
          '${tx.category?.id}_${tx.subcategory?.id}_${tx.amount.abs().toStringAsFixed(2)}_${tx.description}';
      if (seen.add(key)) {
        presets.add(tx);
        if (presets.length >= 4) break;
      }
    }
    if (presets.isEmpty) return const SizedBox.shrink();

    final surface = AppColors.surfaceElevated(context);
    final border = AppColors.cardBorder(context);

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: SizedBox(
        height: 36,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: presets.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final preset = presets[index];
            final catName = preset.category?.localizedName(l10n) ?? '';
            final labelText = preset.description.isNotEmpty
                ? preset.description
                : catName;
            final amountText = AmountExpressionParser.formatResult(
              preset.amount.abs(),
            );
            final sym = currencySymbol ?? '';
            final fullAmount = sym.isEmpty ? amountText : '$amountText $sym';

            return Material(
              color: surface,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  AppHaptics.selection();
                  _ctrl.amount.number = preset.amount.abs();
                  _ctrl.category = preset.category;
                  _ctrl.subcategory = preset.subcategory;
                  _ctrl.description.text = preset.description;
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        CategoryIconHelper.getCategoryIcon(preset.category),
                        size: 15,
                        color: accent,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '$labelText · $fullAmount',
                        style: AppTextStyle.text12w600(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TypeSegmentedControl extends StatelessWidget {
  const _TypeSegmentedControl({
    required this.value,
    required this.expenseLabel,
    required this.incomeLabel,
    required this.onChanged,
    this.transferLabel,
    this.onTransferTap,
  });

  final TransactionType value;
  final String expenseLabel;
  final String incomeLabel;
  final ValueChanged<TransactionType> onChanged;
  final String? transferLabel;
  final VoidCallback? onTransferTap;

  @override
  Widget build(BuildContext context) {
    final isExpense = value == TransactionType.expense;
    final isIncome = value == TransactionType.income;
    const expenseColor = AppColors.expense;
    final incomeColor = AppColors.incomeOnSurface(context);
    final transferColor = AppColors.primary(context);

    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow(context),
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(color: AppColors.outlineVariant(context)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentButton(
              label: expenseLabel,
              isSelected: isExpense,
              activeColor: expenseColor,
              onTap: () => onChanged(TransactionType.expense),
            ),
          ),
          Expanded(
            child: _SegmentButton(
              label: incomeLabel,
              isSelected: isIncome,
              activeColor: incomeColor,
              onTap: () => onChanged(TransactionType.income),
            ),
          ),
          if (transferLabel != null && onTransferTap != null)
            Expanded(
              child: _SegmentButton(
                label: transferLabel!,
                isSelected: false,
                activeColor: transferColor,
                onTap: onTransferTap!,
              ),
            ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.isSelected,
    required this.activeColor,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final Color activeColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: isSelected ? activeColor : Colors.transparent,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isSelected ? null : onTap,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle.text14w600(
                  color: isSelected
                      ? Colors.white
                      : AppColors.neutralSecondary(context),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GroupedParamTile extends StatelessWidget {
  const _GroupedParamTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
    this.trailingIcon,
    this.expandLabel = true,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;
  final IconData? trailingIcon;
  final bool expandLabel;

  @override
  Widget build(BuildContext context) {
    final textWidget = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTextStyle.titleMd(
        color: AppColors.onSurface(context),
      ),
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            mainAxisSize: expandLabel ? MainAxisSize.max : MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: iconColor),
              const SizedBox(width: 10),
              if (expandLabel) Expanded(child: textWidget) else textWidget,
              if (trailingIcon != null) ...[
                const SizedBox(width: 6),
                Icon(
                  trailingIcon,
                  size: 18,
                  color: AppColors.onSurfaceVariant(context),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
