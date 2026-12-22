import 'package:pecunia/screen/transaction_form/widgets/amount_keypad.dart';
import 'package:pecunia/util/ext_double.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/recurring_rule.dart';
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
import 'package:pecunia/util/reveal_field.dart';
import 'package:pecunia/util/sheet_save.dart';
import 'package:pecunia/util/transaction_undo_helper.dart';
import 'package:pecunia/widgets/app_bottom_sheet.dart';
import 'package:pecunia/widgets/app_card.dart';
import 'package:pecunia/widgets/fields/app_date_time_field.dart';
import 'package:pecunia/widgets/dialogs/confirm_delete_dialog.dart';
import 'package:pecunia/widgets/setting_transaction/category_grid_picker.dart';
import 'package:pecunia/widgets/setting_transaction/setting_transaction_controller.dart';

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
  bool _choosingCategory = false;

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
    final isEditing = _ctrl.transaction.id != 0;
    final checkout = !isEditing && widget.args.sourceShoppingListId != null;
    final title = checkout
        ? l10n.tranItemExpense
        : isEditing
        ? l10n.settingTranTitle
        : l10n.settingTranTitleNew;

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
    final media = MediaQuery.of(context);
    final useKeypad =
        media.size.height >= 640 &&
        media.textScaler.scale(16) <= 22 &&
        !media.accessibleNavigation;
    final recent = ref.watch(
      transactionNotifierProvider.select((s) => s.transactions),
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

        final counts = <int, int>{};
        for (final tx in recent) {
          final id = tx.category?.id;
          if (id != null &&
              tx.walletId == activeWallet?.id &&
              tx.type == _ctrl.type &&
              tx.transferGroupId == null) {
            counts[id] = (counts[id] ?? 0) + 1;
          }
        }
        final preferred = counts.keys.toList()
          ..sort((a, b) => counts[b]!.compareTo(counts[a]!));
        return Column(
          mainAxisSize: widget.isSheet ? MainAxisSize.min : MainAxisSize.max,
          children: [
            if (widget.isSheet) ...[
              const SizedBox(height: 10),
              const BottomSheetHandle(),
            ],
            TransactionFormHeader(
              title: title,
              walletLabel: wallets.length > 1
                  ? [
                      if (activeWallet != null)
                        activeWallet.name
                      else
                        l10n.walletsTitle,
                      ?activeWallet?.currency?.code,
                    ].join(' · ')
                  : null,
              onPickWallet: () => _pickWallet(wallets),
              isEditing: isEditing,
              onClose: () => _close(),
              onDelete: _delete,
            ),
            Flexible(
              fit: widget.isSheet ? FlexFit.loose : FlexFit.tight,
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => FocusScope.of(context).unfocus(),
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(0, 6, 0, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Expenses / Income / Transfer pill toggle
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (!checkout && linkedShoppingList == null)
                              TransactionTypeControl(
                                value: _ctrl.type,
                                expenseLabel: l10n.settingTranExpenses,
                                incomeLabel: l10n.settingTranIncome,
                                transferLabel: !isEditing && wallets.length > 1
                                    ? l10n.betweenWallets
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
                                  if (widget.args.sourceShoppingListId ==
                                      listId) {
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
                            AppSpaces.v10,
                            // Hero Amount Field
                            HeroAmountField(
                              key: _amountKey,
                              useKeypad: useKeypad,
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
                            AppDateTimeField(
                              compact: true,
                              value: _ctrl.datetime,
                              onChanged: _ctrl.setDatetime,
                            ),
                          ],
                        ),
                      ),
                      if (!isEditing)
                        TransactionRecentPresets(
                          categoriesOnly: checkout,
                          walletId: activeWallet?.id ?? _ctrl.walletId,
                          type: _ctrl.type,
                          currencySymbol: currencySymbol,
                          onSelected: (preset) {
                            AppHaptics.selection();
                            if (!checkout) {
                              _ctrl.amount.number = preset.amount.abs();
                            }
                            _choosingCategory = false;
                            _ctrl.category = preset.category;
                            _ctrl.subcategory = preset.subcategory;
                            if (!checkout) {
                              _ctrl.description.text = preset.description;
                            }
                            FocusScope.of(context).unfocus();
                          },
                        ),
                      AppSpaces.v10,
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              l10n.categoriesTitle,
                              style: AppTextStyle.labelMd(
                                color: AppColors.onSurfaceVariant(context),
                              ),
                            ),
                            const SizedBox(height: 8),
                            AnimatedSize(
                              duration: MediaQuery.disableAnimationsOf(context)
                                  ? Duration.zero
                                  : const Duration(milliseconds: 180),
                              alignment: Alignment.topCenter,
                              curve: Curves.easeOutCubic,
                              child: CategoryGridPicker(
                                key: _categoryKey,
                                onExpand: _choosingCategory
                                    ? null
                                    : () => setState(
                                        () => _choosingCategory = true,
                                      ),
                                preferredIds: preferred.take(6).toList(),
                                type: _ctrl.type,
                                selectedCategory: _ctrl.category,
                                selectedSubcategory: _ctrl.subcategory,
                                onCategoryChanged: (value) {
                                  if ((_ctrl.amount.completeAmount ?? 0) > 0) {
                                    FocusScope.of(context).unfocus();
                                  } else {
                                    revealField(
                                      context,
                                      _amountKey,
                                      focus: _amountFocus,
                                    );
                                  }
                                  setState(() => _choosingCategory = false);
                                  if (value?.id != _ctrl.category?.id) {
                                    AppHaptics.selection();
                                    _ctrl.category = value;
                                  }
                                },
                                onSubcategoryChanged: (value) =>
                                    _ctrl.subcategory = value,
                                errorText: _ctrl.errorCategory,
                              ),
                            ),
                            AppSpaces.v14,
                            if (!isEditing && !checkout) ...[
                              AppCard(
                                clipBehavior: Clip.antiAlias,
                                child: GroupedParamTile(
                                  icon: Icons.repeat_rounded,
                                  iconColor: accent,
                                  label:
                                      '${l10n.tranRepeatLabel}: ${_repeatLabel(l10n, _ctrl.repeatFrequency)}',
                                  trailingIcon: Icons.unfold_more_rounded,
                                  onTap: () => _pickRepeat(l10n),
                                ),
                              ),
                              AppSpaces.v10,
                            ],
                            // Description outlined card
                            AppCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: TextField(
                                focusNode: _descriptionFocus,
                                controller: _ctrl.description,
                                textCapitalization:
                                    TextCapitalization.sentences,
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
                    ],
                  ),
                ),
              ),
            ),
            if (useKeypad)
              ListenableBuilder(
                listenable: _amountFocus,
                builder: (_, _) => _amountFocus.hasFocus
                    ? AmountKeypad(controller: _ctrl.amount, accent: accent)
                    : const SizedBox.shrink(),
              ),
            if (checkout)
              ListenableBuilder(
                listenable: _ctrl.amount,
                builder: (context, _) {
                  final initial = _ctrl.transaction.amount.abs();
                  final value = _ctrl.amount.completeAmount;
                  if (initial == 0 ||
                      value == null ||
                      (initial - value).abs() < 0.005) {
                    return const SizedBox.shrink();
                  }
                  final difference = value - initial;
                  return Text(
                    '${l10n.shoppingListTotalPlannedValue(initial.formatCurrency(currencySymbol))} · ${difference > 0 ? "+" : ""}${difference.formatCurrency(currencySymbol)}',
                    textAlign: TextAlign.center,
                  );
                },
              ),
            ListenableBuilder(
              listenable: _ctrl.amount,
              builder: (context, _) => TransactionSaveButton(
                onEnterAmount: () {
                  _amountFocus.requestFocus();
                  revealField(context, _amountKey);
                },
                hasAmount: (_ctrl.amount.completeAmount ?? 0) > 0,
                isExpense: isExpense,
                bottomPadding: widget.isSheet
                    ? (systemBottom > 0 ? systemBottom : 16)
                    : 14,
                onSave: _isSaving ? null : _save,
              ),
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
    final rows = await deleteTransactionWithUndo(
      context,
      ref,
      target.id,
      bottomMargin: widget.isSheet ? 108 : 16,
    );
    if (mounted && rows.isNotEmpty) _close(true);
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
