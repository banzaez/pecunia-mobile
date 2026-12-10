import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/screen/transaction_form/transaction_form_arguments.dart';
import 'package:pecunia/styles/app_border_style.dart';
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
                  _HeroAmountField(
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
                    wrapCategories: true,
                    horizontalPadding: EdgeInsets.zero,
                  ),
                  AppSpaces.v20,
                  _QuickDateRow(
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

class _HeroAmountField extends StatelessWidget {
  const _HeroAmountField({
    required this.controller,
    required this.autofocus,
    required this.isExpense,
    required this.accentColor,
    required this.onSubmitted,
    this.currencySymbol,
    this.errorText,
  });

  final TextEditingController controller;
  final bool autofocus;
  final bool isExpense;
  final Color accentColor;
  final VoidCallback onSubmitted;
  final String? currencySymbol;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null;
    final borderColor = hasError
        ? AppColors.error
        : accentColor.withValues(alpha: 0.25);
    final sign = isExpense ? '−' : '+';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor, width: 1.2),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                sign,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: accentColor,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: IntrinsicWidth(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 80),
                    child: TextField(
                      controller: controller,
                      autofocus: autofocus,
                      textAlign: TextAlign.center,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'(^\d*[\.,]?\d{0,2})'),
                        ),
                      ],
                      textInputAction: TextInputAction.next,
                      onSubmitted: (_) => onSubmitted(),
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                      decoration: InputDecoration(
                        hintText: '0.00',
                        hintStyle: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurface.withValues(alpha: 0.25),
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
              if (currencySymbol != null && currencySymbol!.isNotEmpty) ...[
                const SizedBox(width: 8),
                Text(
                  currencySymbol!,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: AppColors.neutralSecondary(context),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(left: 12, top: 6),
            child: Text(
              errorText!,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppColors.error),
            ),
          ),
      ],
    );
  }
}

class _QuickDateRow extends StatelessWidget {
  const _QuickDateRow({
    required this.datetime,
    required this.isExpanded,
    required this.onSelectToday,
    required this.onSelectYesterday,
    required this.onToggleCustom,
  });

  final DateTime datetime;
  final bool isExpanded;
  final VoidCallback onSelectToday;
  final VoidCallback onSelectYesterday;
  final VoidCallback onToggleCustom;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isToday = datetime.isToday;
    final isYesterday = datetime.isYesterday;
    final isCustomDate = !isToday && !isYesterday;

    final customLabel = isCustomDate
        ? '${datetime.formatDDMMYYYY} · ${datetime.formatHourMin}'
        : datetime.formatHourMin;

    return Row(
      children: [
        _DatePresetChip(
          label: l10n.dateToday,
          isSelected: isToday && !isExpanded,
          onTap: onSelectToday,
        ),
        const SizedBox(width: 8),
        _DatePresetChip(
          label: l10n.dateYesterday,
          isSelected: isYesterday && !isExpanded,
          onTap: onSelectYesterday,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _DatePresetChip(
            label: customLabel,
            icon: isExpanded
                ? Icons.keyboard_arrow_up_rounded
                : Icons.calendar_today_rounded,
            isSelected: isExpanded || isCustomDate,
            onTap: onToggleCustom,
          ),
        ),
      ],
    );
  }
}

class _DatePresetChip extends StatelessWidget {
  const _DatePresetChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final foreground = isSelected
        ? AppColors.primary
        : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.78);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppBorderStyle.borderRadius,
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected
                ? AppColors.primary.withValues(alpha: 0.14)
                : AppBorderStyle.fillColor(brightness),
            borderRadius: AppBorderStyle.borderRadius,
            border: Border.all(
              color: isSelected
                  ? AppColors.primary
                  : AppBorderStyle.borderColor(brightness),
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15, color: foreground),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.text14w400(color: foreground).copyWith(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
