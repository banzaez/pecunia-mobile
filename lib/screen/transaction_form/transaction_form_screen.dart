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
import 'package:pecunia/providers/shopping_list_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/transaction_form/transaction_form_arguments.dart';
import 'package:pecunia/screen/transaction_form/widgets/grouped_param_tile.dart';
import 'package:pecunia/screen/transaction_form/widgets/hero_amount_field.dart';
import 'package:pecunia/screen/transaction_form/widgets/linked_shopping_list_banner.dart';
import 'package:pecunia/screen/transaction_form/widgets/repeat_picker_sheet.dart';
import 'package:pecunia/screen/transaction_form/widgets/transaction_form_header.dart';
import 'package:pecunia/screen/transaction_form/widgets/transaction_recent_presets.dart';
import 'package:pecunia/screen/transaction_form/widgets/transaction_save_button.dart';
import 'package:pecunia/screen/transaction_form/widgets/transaction_type_control.dart';
import 'package:pecunia/screen/transaction_form/widgets/wallet_picker_sheet.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/util/budget_alert_helper.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/util/reveal_field.dart';
import 'package:pecunia/util/sheet_save.dart';
import 'package:pecunia/util/transaction_undo_helper.dart';
import 'package:pecunia/widgets/app_bottom_sheet.dart';
import 'package:pecunia/widgets/app_card.dart';
import 'package:pecunia/widgets/app_date_picker.dart';
import 'package:pecunia/widgets/dialogs/confirm_delete_dialog.dart';
import 'package:pecunia/widgets/setting_transaction/category_grid_picker.dart';
import 'package:pecunia/widgets/setting_transaction/setting_transaction_controller.dart';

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
      body: SafeArea(child: TransactionFormContent(args: args, isSheet: false)),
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
  final _amountKey = GlobalKey();
  final _categoryKey = GlobalKey();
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
    var initial = DateTime(
      _ctrl.datetime.year,
      _ctrl.datetime.month,
      _ctrl.datetime.day,
    );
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
    final existingId = _ctrl.transaction.id;
    final linkedShoppingList = existingId == 0
        ? null
        : ref.watch(
            shoppingListNotifierProvider.select(
              (s) => s.lists
                  .where((l) => l.linkedTransactionId == existingId)
                  .firstOrNull,
            ),
          );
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
            TransactionFormHeader(
              title: title,
              isEditing: isEditing,
              onClose: () => _close(),
              onDelete: _delete,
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
                      TransactionTypeControl(
                        value: _ctrl.type,
                        expenseLabel: l10n.settingTranExpenses,
                        incomeLabel: l10n.settingTranIncome,
                        transferLabel: !isEditing && wallets.length > 1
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
                      if (linkedShoppingList != null) ...[
                        AppSpaces.v12,
                        LinkedShoppingListBanner(
                          list: linkedShoppingList,
                          onTap: () {
                            final listId = linkedShoppingList.id;
                            if (widget.args.sourceShoppingListId == listId) {
                              _close();
                              return;
                            }
                            if (widget.isSheet) {
                              Navigator.of(context).pop();
                            }
                            context.push('/lists/$listId');
                          },
                        ),
                      ],
                      AppSpaces.v14,
                      if (wallets.length > 1) ...[
                        AppCard(
                          clipBehavior: Clip.antiAlias,
                          child: GroupedParamTile(
                            icon: Icons.account_balance_wallet_outlined,
                            iconColor: accent,
                            label: activeWallet == null
                                ? l10n.walletsTitle
                                : [
                                    activeWallet.name,
                                    ?activeWallet.currency?.code,
                                  ].join(' · '),
                            trailingIcon: Icons.unfold_more_rounded,
                            onTap: () => _pickWallet(wallets),
                          ),
                        ),
                        AppSpaces.v10,
                      ],
                      // Hero Amount Field
                      HeroAmountField(
                        key: _amountKey,
                        controller: _ctrl.amount,
                        focusNode: _amountFocus,
                        autofocus: !isEditing && !widget.isSheet,
                        isExpense: isExpense,
                        accentColor: accent,
                        currencySymbol: currencySymbol,
                        errorText: _ctrl.errorAmount,
                        onSubmitted: () {
                          if (_ctrl.category == null) {
                            revealField(context, _categoryKey);
                          } else {
                            _descriptionFocus.requestFocus();
                          }
                        },
                      ),
                      if (!isEditing)
                        TransactionRecentPresets(
                          walletId: activeWallet?.id ?? _ctrl.walletId,
                          type: _ctrl.type,
                          currencySymbol: currencySymbol,
                          accent: accent,
                          onSelected: (preset) {
                            AppHaptics.selection();
                            _ctrl.amount.number = preset.amount.abs();
                            _ctrl.category = preset.category;
                            _ctrl.subcategory = preset.subcategory;
                            _ctrl.description.text = preset.description;
                            FocusScope.of(context).unfocus();
                          },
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
                            Flexible(
                              child: Text(
                                _ctrl.category!.localizedName(l10n),
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyle.labelMd(color: accent),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      CategoryGridPicker(
                        key: _categoryKey,
                        type: _ctrl.type,
                        selectedCategory: _ctrl.category,
                        selectedSubcategory: _ctrl.subcategory,
                        onCategoryChanged: (value) {
                          FocusScope.of(context).unfocus();
                          if (value?.id != _ctrl.category?.id) {
                            _ctrl.category = value;
                          }
                        },
                        onSubcategoryChanged: (value) =>
                            _ctrl.subcategory = value,
                        errorText: _ctrl.errorCategory,
                      ),
                      AppSpaces.v14,
                      // Grouped Parameters Card (Date & Time, Wallet, Repeat)
                      AppCard(
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            IntrinsicHeight(
                              child: Row(
                                children: [
                                  Expanded(
                                    child: GroupedParamTile(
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
                                  GroupedParamTile(
                                    icon: Icons.access_time_rounded,
                                    iconColor: accent,
                                    label: _ctrl.datetime.formatHourMin,
                                    expandLabel: false,
                                    onTap: _pickTime,
                                  ),
                                ],
                              ),
                            ),
                            if (!isEditing) ...[
                              Divider(
                                height: 1,
                                thickness: 1,
                                color: AppColors.outlineVariant(context),
                              ),
                              GroupedParamTile(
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
                      AppCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: TextField(
                          focusNode: _descriptionFocus,
                          controller: _ctrl.description,
                          textCapitalization: TextCapitalization.sentences,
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
            TransactionSaveButton(
              isExpense: isExpense,
              bottomPadding: widget.isSheet
                  ? (systemBottom > 0 ? systemBottom : 16)
                  : 14,
              onSave: _isSaving ? null : _save,
            ),
          ],
        );
      },
    );
  }

  Future<void> _pickWallet(List<Wallet> wallets) async {
    final selected = await appBottomSheet<Wallet>(
      context,
      WalletPickerSheet(wallets: wallets, selectedWalletId: _ctrl.walletId),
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
    final picked = await appBottomSheet<(RecurringFrequency?,)>(
      context,
      RepeatPickerSheet(currentFrequency: _ctrl.repeatFrequency),
    );
    if (picked != null && mounted) {
      AppHaptics.selection();
      _ctrl.repeatFrequency = picked.$1;
    }
  }

  Future<void> _delete() async {
    final confirmed = await showConfirmDeleteDialog(context);
    if (!confirmed || !mounted) return;
    final target = _ctrl.transaction;
    final linkedListId = ref
        .read(shoppingListNotifierProvider)
        .lists
        .where((l) => l.linkedTransactionId == target.id)
        .firstOrNull
        ?.id;
    final shoppingNotifier = ref.read(shoppingListNotifierProvider.notifier);
    final deleted = await ref
        .read(transactionNotifierProvider.notifier)
        .deleteSQL(target.id);
    if (!mounted) return;
    if (ref.read(transactionNotifierProvider).error == null) {
      showTransactionUndoSnackBar(
        context,
        ref,
        deleted.isNotEmpty ? deleted : [target],
        bottomMargin: widget.isSheet ? 108 : 16,
        onRestored: linkedListId == null
            ? null
            : (newId) => shoppingNotifier.linkTransaction(linkedListId, newId),
      );
      _close(true);
    }
  }

  Future<void> _save() async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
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
        validate: () {
          final valid = _ctrl.isOk(
            l10n.tranItemErrorAmount,
            l10n.tranItemErrorCategory,
          );
          if (_ctrl.errorAmount != null) {
            revealField(context, _amountKey, focus: _amountFocus);
          } else if (_ctrl.errorCategory != null) {
            revealField(context, _categoryKey);
          }
          return valid;
        },
        applyChanges: () {},
        persist: () async {
          final tx = _ctrl.buildTransaction();
          if (tx.id == 0) {
            final createdId = await txNotifier.addSQL(tx);
            if (createdId != null &&
                ref.read(transactionNotifierProvider).error == null) {
              await widget.args.onCreated?.call(createdId, tx);
            }
          } else {
            await txNotifier.updateSQL(tx);
          }
        },
        hasError: () => ref.read(transactionNotifierProvider).error != null,
        popResult: true,
      );

      if (saved) {
        final walletId = updated.walletId != 0
            ? updated.walletId
            : fallbackWalletId;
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
      if (mounted) setState(() => _isSaving = false);
    }
  }
}
