import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/screen/transaction_form/transaction_form_arguments.dart';
import 'package:pecunia/screen/transaction_form/widgets/hero_amount_field.dart';
import 'package:pecunia/screen/transaction_form/widgets/quick_date_row.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/util/sheet_save.dart';
import 'package:pecunia/widgets/fields/app_switch.dart';
import 'package:pecunia/widgets/fields/base_field.dart';
import 'package:pecunia/widgets/fields/pick_date/pick_date.dart';
import 'package:pecunia/widgets/setting_transaction/category_chip_picker.dart';
import 'package:pecunia/widgets/setting_transaction/setting_transaction_controller.dart';

class TransactionFormScreen extends ConsumerStatefulWidget {
  const TransactionFormScreen({super.key, required this.args});

  final TransactionFormArguments args;

  @override
  ConsumerState<TransactionFormScreen> createState() =>
      _TransactionFormScreenState();
}

class _TransactionFormScreenState extends ConsumerState<TransactionFormScreen> {
  late SettingTransactionController _ctrl;
  final FocusNode _descriptionFocus = FocusNode();
  bool _showCustomDate = false;

  @override
  void initState() {
    super.initState();
    _ctrl = SettingTransactionController(
      type: widget.args.type,
      transaction: widget.args.transaction,
    );
    _showCustomDate =
        widget.args.transaction != null &&
        !_ctrl.datetime.isToday &&
        !_ctrl.datetime.isYesterday;
  }

  @override
  void dispose() {
    _descriptionFocus.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  Color get _accentColor =>
      _ctrl.type == TransactionType.income ? AppColors.income : AppColors.expense;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isEditing = _ctrl.transaction.id != 0;
    final title = isEditing ? l10n.settingTranTitle : l10n.settingTranTitleNew;

    final targetWalletId = isEditing
        ? _ctrl.transaction.walletId
        : ref.watch(transactionNotifierProvider.select((s) => s.walletId));
    final wallets = ref.watch(walletNotifierProvider.select((s) => s.wallets));
    final activeWallet =
        wallets.where((w) => w.id == targetWalletId).firstOrNull;
    final currencySymbol = activeWallet?.currency?.symbol;

    return ListenableBuilder(
      listenable: _ctrl,
      builder: (context, _) {
        final accent = _accentColor;
        final isExpense = _ctrl.type == TransactionType.expense;

        return Scaffold(
          resizeToAvoidBottomInset: true,
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.close_rounded),
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              onPressed: () => context.pop(),
            ),
            centerTitle: true,
            title: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                if (activeWallet != null && activeWallet.name.isNotEmpty)
                  Text(
                    activeWallet.name,
                    style: AppTextStyle.text12w400(
                      color: AppColors.neutralSecondary(context),
                    ),
                  ),
              ],
            ),
          ),
          body: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => FocusScope.of(context).unfocus(),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: AppSwitch<TransactionType>(
                      onChange: (value) => _ctrl.type = value,
                      values: [
                        AppSwitchValue(
                          label: l10n.settingTranExpenses,
                          value: TransactionType.expense,
                          color: AppColors.expense,
                        ),
                        AppSwitchValue(
                          label: l10n.settingTranIncome,
                          value: TransactionType.income,
                          color: AppColors.income,
                        ),
                      ],
                      value: _ctrl.type,
                    ),
                  ),
                  AppSpaces.v16,
                  HeroAmountField(
                    controller: _ctrl.amount,
                    autofocus: !isEditing,
                    isExpense: isExpense,
                    accentColor: accent,
                    currencySymbol: currencySymbol,
                    errorText: _ctrl.errorAmount,
                    onSubmitted: () => _descriptionFocus.requestFocus(),
                  ),
                  AppSpaces.v20,
                  CategoryChipPicker(
                    type: _ctrl.type,
                    selectedCategory: _ctrl.category,
                    selectedSubcategory: _ctrl.subcategory,
                    onCategoryChanged: (value) => _ctrl.category = value,
                    onSubcategoryChanged: (value) => _ctrl.subcategory = value,
                    errorText: _ctrl.errorCategory,
                  ),
                  AppSpaces.v20,
                  QuickDateRow(
                    datetime: _ctrl.datetime,
                    isExpanded: _showCustomDate,
                    onSelectToday: () {
                      _ctrl.setDatePreservingTime(DateTime.now());
                      setState(() => _showCustomDate = false);
                    },
                    onSelectYesterday: () {
                      _ctrl.setDatePreservingTime(
                        DateTime.now().subtract(const Duration(days: 1)),
                      );
                      setState(() => _showCustomDate = false);
                    },
                    onToggleCustom: () {
                      setState(() => _showCustomDate = !_showCustomDate);
                    },
                  ),
                  if (_showCustomDate) ...[
                    AppSpaces.v12,
                    PickDate(
                      onChanged: (value, type) {
                        if (value != null) _ctrl.setDatetime(value);
                      },
                      initDate: _ctrl.datetime,
                    ),
                  ],
                  AppSpaces.v16,
                  BaseField(
                    focusNode: _descriptionFocus,
                    controller: _ctrl.description,
                    minLines: 1,
                    maxLines: 3,
                    labelText: l10n.settingTranDescription,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _save(),
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _save,
                  child: Text(l10n.settingTranSave),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);

    await saveSheetAndPop(
      context: context,
      validate: () =>
          _ctrl.isOk(l10n.tranItemErrorAmount, l10n.tranItemErrorCategory),
      applyChanges: () {},
      persist: () async {
        final updated = _ctrl.buildTransaction();
        final notifier = ref.read(transactionNotifierProvider.notifier);
        if (updated.id == 0) {
          await notifier.addSQL(updated);
        } else {
          await notifier.updateSQL(updated);
        }
      },
      hasError: () => ref.read(transactionNotifierProvider).error != null,
      popResult: true,
    );
  }
}
