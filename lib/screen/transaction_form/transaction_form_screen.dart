import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/screen/recurring/missed_runs.dart';
import 'package:pecunia/models/recurring_rule.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/budget_notifier.dart';
import 'package:pecunia/providers/recurring_notifier.dart';
import 'package:pecunia/providers/shopping_list_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/providers/transaction_session.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/router/app_router.dart';
import 'package:pecunia/screen/transaction_form/transaction_form_arguments.dart';
import 'package:pecunia/screen/transaction_form/widgets/amount_keypad.dart';
import 'package:pecunia/screen/transaction_form/widgets/budget_preview.dart';
import 'package:pecunia/screen/transaction_form/widgets/hero_amount_field.dart';
import 'package:pecunia/screen/transaction_form/widgets/linked_shopping_list_banner.dart';
import 'package:pecunia/screen/transaction_form/widgets/repeat_picker_sheet.dart';
import 'package:pecunia/screen/transaction_form/widgets/transaction_form_header.dart';
import 'package:pecunia/screen/transaction_form/widgets/transaction_form_sections.dart';
import 'package:pecunia/screen/transaction_form/widgets/transaction_recent_presets.dart';
import 'package:pecunia/screen/transaction_form/widgets/transaction_save_button.dart';
import 'package:pecunia/screen/transaction_form/widgets/transaction_type_control.dart';
import 'package:pecunia/screen/transaction_form/widgets/wallet_picker_sheet.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/util/budget_alert_helper.dart';
import 'package:pecunia/util/reveal_field.dart';
import 'package:pecunia/util/sheet_save.dart';
import 'package:pecunia/util/transaction_undo_helper.dart';
import 'package:pecunia/widgets/app_bottom_sheet.dart';
import 'package:pecunia/widgets/dialogs/confirm_delete_dialog.dart';
import 'package:pecunia/widgets/fields/app_date_time_field.dart';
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
  late final Map<(int, TransactionType), Draft> _drafts;
  bool _saved = false;
  bool get _plain =>
      widget.args.transaction == null &&
      widget.args.onCreated == null &&
      widget.args.sourceShoppingListId == null;
  Future<void> _restore() async {
    if (!mounted || !_plain) return;
    final draft = _drafts.remove((_ctrl.walletId, _ctrl.type));
    if (draft == null) return;
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.uxDraft),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.dialogDeleteDelete),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.categoriesRestore),
          ),
        ],
      ),
    );
    if (ok == null) {
      _drafts[(draft.tx.walletId, draft.tx.type)] = draft;
      return;
    }
    if (!mounted || !ok) return;
    _ctrl.amount.text = draft.expression;
    _ctrl.category = draft.tx.category;
    _ctrl.subcategory = draft.tx.subcategory;
    _ctrl.description.text = draft.tx.description;
    _ctrl.datetime = draft.tx.createdAt;
    _ctrl.repeatFrequency = draft.frequency;
  }

  @override
  void initState() {
    super.initState();
    _drafts = ref.read(draftsProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) => _restore());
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
    if (_plain &&
        !_saved &&
        (_ctrl.amount.text.isNotEmpty ||
            _ctrl.category != null ||
            _ctrl.description.text.isNotEmpty)) {
      _drafts[(_ctrl.walletId, _ctrl.type)] = (
        tx: _ctrl.buildTransaction(),
        expression: _ctrl.amount.text,
        frequency: _ctrl.repeatFrequency,
      );
    }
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
        final scrollHeader =
            media.textScaler.scale(16) > 24 || media.size.height < 480;
        final header = TransactionFormHeader(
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
        );
        return Column(
          mainAxisSize: widget.isSheet ? MainAxisSize.min : MainAxisSize.max,
          children: [
            if (widget.isSheet) ...[
              const SizedBox(height: 10),
              const BottomSheetHandle(),
            ],
            if (!scrollHeader) header,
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
                      if (scrollHeader) header,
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
                                    ? l10n.homeButtonTransfer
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
                            TransactionDescriptionCard(
                              repeatAction: isEditing || checkout
                                  ? null
                                  : TextButton.icon(
                                      icon: const Icon(
                                        Icons.repeat_rounded,
                                        size: 18,
                                      ),
                                      label: Text(
                                        _ctrl.repeatFrequency == null
                                            ? l10n.tranRepeatLabel
                                            : _repeatLabel(
                                                l10n,
                                                _ctrl.repeatFrequency,
                                              ),
                                      ),
                                      onPressed: () => _pickRepeat(l10n),
                                    ),
                              focusNode: _descriptionFocus,
                              controller: _ctrl.description,
                              label: l10n.settingTranDescription,
                              textColor: titleColor,
                              onSubmitted: _save,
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
              TransactionCheckoutDeltaNotice(
                amountController: _ctrl.amount,
                initialAmount: _ctrl.transaction.amount,
                currencySymbol: currencySymbol,
              ),
            if (!isEditing && isExpense && _ctrl.category != null)
              BudgetPreview(
                wallet: activeWallet?.id ?? _ctrl.walletId,
                category: _ctrl.category!.id,
                date: _ctrl.datetime,
                amount: _ctrl.amount,
                symbol: currencySymbol,
              ),
            ListenableBuilder(
              listenable: Listenable.merge([_ctrl.amount, _amountFocus]),
              builder: (context, _) => TransactionSaveButton(
                onHideKeypad: useKeypad && _amountFocus.hasFocus
                    ? _amountFocus.unfocus
                    : null,
                onEnterAmount: () {
                  _amountFocus.requestFocus();
                  revealField(context, _amountKey);
                },
                hasAmount: (_ctrl.amount.completeAmount ?? 0) > 0,
                isExpense: isExpense,
                bottomPadding: widget.isSheet
                    ? (systemBottom > 0 ? systemBottom : 16)
                    : 14,
                onAgain:
                    !_isSaving &&
                        !isEditing &&
                        !checkout &&
                        widget.args.onCreated == null
                    ? () => _save(again: true)
                    : null,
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

  String _repeatLabel(AppLocalizations l10n, RecurringFrequency? freq) =>
      transactionRepeatLabel(l10n, freq);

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

  Future<void> _save({bool again = false}) async {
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

      RecurringRule? pending;
      if (isNew &&
          repeatFreq != null &&
          updated.category != null &&
          updated.amount != 0) {
        final id = updated.walletId == 0 ? fallbackWalletId : updated.walletId;
        final symbol = ref
            .read(walletNotifierProvider)
            .wallets
            .where((w) => w.id == id)
            .firstOrNull
            ?.currency
            ?.symbol;
        pending = await confirmMissedRuns(
          context,
          recurringRuleFromTransaction(
            transaction: updated,
            walletId: id,
            frequency: repeatFreq,
          ),
          symbol,
        );
        if (!mounted || pending == null) return;
      }
      int? inserted;
      final highlight = ref.read(highlightProvider.notifier);
      final router = GoRouter.maybeOf(context);
      final saved = await saveSheetAndPop(
        close: !again,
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
            final createdId = await txNotifier.addSQL(
              tx,
              shoppingListId: widget.args.sourceShoppingListId,
            );
            inserted = createdId;
            if (!mounted) return;
            if (createdId != null &&
                ref.read(transactionNotifierProvider).error == null) {
              await widget.args.onCreated?.call(createdId, tx);
            }
          } else {
            await txNotifier.updateSQL(tx);
          }
        },
        hasError: () =>
            !mounted || ref.read(transactionNotifierProvider).error != null,
        popResult: true,
      );

      if (!saved &&
          mounted &&
          ref.read(transactionNotifierProvider).error != null) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.uxFail)));
      }
      if (saved) {
        _saved = !again;
        if (inserted != null) {
          highlight.mark(inserted!);
          AppHaptics.selection();
          if (widget.args.onCreated == null) {
            showTransactionSavedSnackBar(
              messenger: messenger,
              l10n: l10n,
              transaction: updated.copyWith(id: inserted),
              showEditAction: !again,
              router: router,
            );
          }
        }
        if (again && mounted) {
          _ctrl.amount.clear();
          _ctrl.description.clear();
          _ctrl.category = null;
          _ctrl.repeatFrequency = null;
          _choosingCategory = false;
          revealField(context, _amountKey, focus: _amountFocus);
        }
        final walletId = updated.walletId != 0
            ? updated.walletId
            : fallbackWalletId;
        final savedTx = updated.copyWith(walletId: walletId);

        if (pending != null) {
          try {
            await recurringNotifier.addRule(pending);
            await recurringNotifier.processDueRules();
          } catch (_) {
            messenger.showSnackBar(
              SnackBar(
                content: Text('${l10n.recurringTitle} · ${l10n.uxFail}'),
              ),
            );
          }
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
