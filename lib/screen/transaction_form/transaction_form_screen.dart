import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/transaction.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/screen/transaction_form/transaction_form_arguments.dart';
import 'package:pecunia/screen/transaction_form/widgets/hero_amount_field.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/amount_expression_parser.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/util/category_icon_helper.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/util/sheet_save.dart';
import 'package:pecunia/widgets/app_bottom_sheet.dart';
import 'package:pecunia/widgets/app_bottom_sheet/app_bottom_sheet_layout.dart';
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
      final maxHeight =
          mediaQuery.size.height * 0.9 - mediaQuery.viewInsets.bottom;

      return AnimatedPadding(
        padding: AppBottomSheetLayout.keyboardPadding(sheetContext),
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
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
      backgroundColor: AppColors.sheetBackground(context),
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
  final FocusNode _descriptionFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _ctrl = SettingTransactionController(
      type: widget.args.type,
      transaction: widget.args.transaction,
    );
  }

  @override
  void dispose() {
    _descriptionFocus.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  Color _accentColor(BuildContext context) =>
      _ctrl.type == TransactionType.income
      ? AppColors.incomeOnSurface(context)
      : AppColors.expenseAccent(context);

  String _formatDateLabel(
    DateTime date,
    AppLocalizations l10n,
    String locale,
  ) {
    final monthDay = date.toFormat('MMMM d', locale: locale);
    final capMonthDay = monthDay.isEmpty
        ? ''
        : monthDay[0].toUpperCase() + monthDay.substring(1);
    if (date.isToday) {
      return '${l10n.dateToday}, $capMonthDay';
    }
    if (date.isYesterday) {
      return '${l10n.dateYesterday}, $capMonthDay';
    }
    return date.toFormat('d MMMM yyyy', locale: locale);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _ctrl.datetime,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 5, 12, 31),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEditing = _ctrl.transaction.id != 0;
    final title = isEditing ? l10n.settingTranTitle : l10n.settingTranTitleNew;

    final targetWalletId = isEditing
        ? _ctrl.transaction.walletId
        : ref.watch(transactionNotifierProvider.select((s) => s.walletId));
    final wallets = ref.watch(walletNotifierProvider.select((s) => s.wallets));
    final activeWallet =
        wallets.where((w) => w.id == targetWalletId).firstOrNull;
    final currencySymbol = activeWallet?.currency?.symbol;
    final systemBottom = MediaQuery.paddingOf(context).bottom;

    return ListenableBuilder(
      listenable: _ctrl,
      builder: (context, _) {
        final accent = _accentColor(context);
        final isExpense = _ctrl.type == TransactionType.expense;
        final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);

        return Column(
          mainAxisSize: widget.isSheet ? MainAxisSize.min : MainAxisSize.max,
          children: [
            if (widget.isSheet) ...[
              const SizedBox(height: 10),
              const BottomSheetHandle(),
            ],
            // Header row
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 36,
                    height: 36,
                    child: isEditing
                        ? IconButton(
                            padding: EdgeInsets.zero,
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              size: 20,
                              color: AppColors.errorOnSurface(context),
                            ),
                            tooltip: l10n.dialogDeleteDelete,
                            onPressed: _delete,
                          )
                        : null,
                  ),
                  Expanded(
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: AppTextStyle.text18w700(
                        color: titleColor,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  Material(
                    color: AppColors.surfaceElevated(context),
                    shape: CircleBorder(
                      side: BorderSide(color: AppColors.cardBorder(context)),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _close(),
                      child: SizedBox(
                        width: 36,
                        height: 36,
                        child: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: titleColor,
                        ),
                      ),
                    ),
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
                      // Expenses / Income pill toggle
                      _TypeSegmentedControl(
                        value: _ctrl.type,
                        expenseLabel: l10n.settingTranExpenses,
                        incomeLabel: l10n.settingTranIncome,
                        onChanged: (value) {
                          AppHaptics.selection();
                          _ctrl.type = value;
                        },
                      ),
                      if (!isEditing)
                        _buildRecentPresets(
                          context,
                          l10n,
                          currencySymbol,
                          accent,
                        ),
                      AppSpaces.v14,
                      // Hero Amount Field
                      HeroAmountField(
                        controller: _ctrl.amount,
                        autofocus: !isEditing && !widget.isSheet,
                        isExpense: isExpense,
                        accentColor: accent,
                        currencySymbol: currencySymbol,
                        errorText: _ctrl.errorAmount,
                        onSubmitted: () => _descriptionFocus.requestFocus(),
                      ),
                      AppSpaces.v16,
                      // 4-column Category Grid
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
                      // Split Date & Time pills
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: _DateTimePill(
                              icon: Icons.calendar_today_rounded,
                              label: _formatDateLabel(
                                _ctrl.datetime,
                                l10n,
                                locale,
                              ),
                              onTap: _pickDate,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: _DateTimePill(
                              icon: Icons.access_time_rounded,
                              label: _ctrl.datetime.formatHourMin,
                              onTap: _pickTime,
                            ),
                          ),
                        ],
                      ),
                      AppSpaces.v10,
                      // Description pill field
                      TextField(
                        focusNode: _descriptionFocus,
                        controller: _ctrl.description,
                        minLines: 1,
                        maxLines: 3,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _save(),
                        style: AppTextStyle.text14w400(color: titleColor),
                        decoration: InputDecoration(
                          hintText: l10n.settingTranDescription,
                          hintStyle: AppTextStyle.text14w400(
                            color: AppColors.neutralMuted(context),
                          ),
                          prefixIcon: Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 18,
                            color: AppColors.neutralSecondary(context),
                          ),
                          filled: true,
                          fillColor: AppColors.surfaceElevated(context),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: AppColors.cardBorder(context),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(
                              color: AppColors.cardBorder(context),
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: accent, width: 1.4),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Full-width Save pill button
            Padding(
              padding: EdgeInsets.fromLTRB(
                16,
                8,
                16,
                widget.isSheet ? (systemBottom > 0 ? systemBottom : 16) : 14,
              ),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.brandAccent(context),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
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

  Future<void> _delete() async {
    final confirmed = await showConfirmDeleteDialog(context);
    if (!confirmed || !mounted) return;
    await ref
        .read(transactionNotifierProvider.notifier)
        .deleteSQL(_ctrl.transaction.id);
    if (!mounted) return;
    if (ref.read(transactionNotifierProvider).error == null) {
      _close(true);
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    AppHaptics.light();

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
  });

  final TransactionType value;
  final String expenseLabel;
  final String incomeLabel;
  final ValueChanged<TransactionType> onChanged;

  @override
  Widget build(BuildContext context) {
    final isExpense = value == TransactionType.expense;
    final isIncome = value == TransactionType.income;
    final expenseColor = AppColors.expenseAccent(context);
    final incomeColor = AppColors.brandAccent(context);

    return Container(
      height: 44,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated(context),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.cardBorder(context)),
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

class _DateTimePill extends StatelessWidget {
  const _DateTimePill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? Colors.white : const Color(0xFF0F172A);

    return Material(
      color: AppColors.surfaceElevated(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: AppColors.cardBorder(context)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Icon(
                icon,
                size: 16,
                color: AppColors.neutralSecondary(context),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyle.text14w400(color: fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
