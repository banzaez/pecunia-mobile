import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/finance_categories.dart';
import 'package:pecunia/models/finance_category.dart';
import 'package:pecunia/models/recurring_rule.dart';
import 'package:pecunia/models/transaction_type.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/recurring_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/screen/transaction_form/widgets/hero_amount_field.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/ext_datetime.dart';
import 'package:pecunia/util/reveal_field.dart';
import 'package:pecunia/widgets/app_date_picker.dart';
import 'package:pecunia/widgets/custom_app_bar.dart';
import 'package:pecunia/widgets/dialogs/confirm_delete_dialog.dart';
import 'package:pecunia/widgets/fields/app_switch.dart';
import 'package:pecunia/widgets/fields/number_field.dart';
import 'package:pecunia/widgets/setting_transaction/category_grid_picker.dart';

class RecurringFormScreen extends ConsumerStatefulWidget {
  const RecurringFormScreen({super.key, this.existing});

  final RecurringRule? existing;

  @override
  ConsumerState<RecurringFormScreen> createState() =>
      _RecurringFormScreenState();
}

class _RecurringFormScreenState extends ConsumerState<RecurringFormScreen> {
  late TransactionType _type;
  int _walletId = 0;
  FinanceCategory? _category;
  FinanceCategory? _subcategory;
  late RecurringFrequency _frequency;
  late DateTime _nextRunDate;
  final _amountController = NumberEditingController();
  final _amountFocus = FocusNode();
  final _amountKey = GlobalKey();
  final _categoryKey = GlobalKey();
  final _walletKey = GlobalKey();
  late TextEditingController _descController;
  String? _walletError;
  String? _amountError;
  String? _categoryError;
  var _isSaving = false;

  @override
  void initState() {
    super.initState();
    _amountController.addListener(() {
      if (_amountError != null && (_amountController.completeAmount ?? 0) > 0) {
        setState(() => _amountError = null);
      }
    });
    final wallets = ref.read(walletNotifierProvider).wallets;
    final existing = widget.existing;
    if (existing != null) {
      _type = existing.amount >= 0
          ? TransactionType.income
          : TransactionType.expense;
      _walletId = existing.walletId;
      _category = FinanceCategories.getCategoryById(existing.categoryId);
      _subcategory = existing.subcategoryId != null
          ? FinanceCategories.getCategoryById(existing.subcategoryId!)
          : null;
      _frequency = existing.frequency;
      _nextRunDate = existing.nextRunDate;
      _amountController.number = existing.amount.abs();
      _descController = TextEditingController(text: existing.description);
    } else {
      _type = TransactionType.expense;
      _walletId = wallets.isNotEmpty ? wallets.first.id : 0;
      _frequency = RecurringFrequency.monthly;
      final now = DateTime.now();
      _nextRunDate = DateTime(now.year, now.month, now.day);
      _descController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _amountFocus.dispose();
    _amountController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final firstDate = DateTime(2000);
    final lastDate = DateTime(now.year + 5, 12, 31);
    var initial = DateTime(
      _nextRunDate.year,
      _nextRunDate.month,
      _nextRunDate.day,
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
      setState(() {
        _nextRunDate = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  Future<void> _save(List<Wallet> wallets) async {
    if (_isSaving) return;
    final l10n = AppLocalizations.of(context);
    final rawAmount = _amountController.completeAmount ?? 0.0;

    final walletError = !wallets.any((w) => w.id == _walletId)
        ? l10n.walletFieldEmpty
        : null;
    final amountError = (!rawAmount.isFinite || rawAmount <= 0)
        ? l10n.tranItemErrorAmount
        : null;
    final categoryError = _category == null ? l10n.tranItemErrorCategory : null;

    if (walletError != null || amountError != null || categoryError != null) {
      setState(() {
        _walletError = walletError;
        _amountError = amountError;
        _categoryError = categoryError;
      });
      if (walletError != null) {
        revealField(context, _walletKey);
      } else if (amountError != null) {
        revealField(context, _amountKey, focus: _amountFocus);
      } else {
        revealField(context, _categoryKey);
      }
      return;
    }

    setState(() => _isSaving = true);
    try {
      final signedAmount = _type == TransactionType.income
          ? rawAmount
          : -rawAmount;
      final existing = widget.existing;
      final rule = RecurringRule(
        id: existing?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        walletId: _walletId,
        amount: signedAmount,
        categoryId: _category!.id,
        subcategoryId: _subcategory?.id,
        description: _descController.text.trim(),
        frequency: _frequency,
        nextRunDate: _nextRunDate,
        isPaused: existing?.isPaused ?? false,
      );

      final notifier = ref.read(recurringNotifierProvider.notifier);
      if (existing != null) {
        await notifier.updateRule(rule);
      } else {
        await notifier.addRule(rule);
      }
      if (mounted) {
        context.pop(true);
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _delete() async {
    final existing = widget.existing;
    if (existing == null) return;
    final confirmed = await showConfirmDeleteDialog(context);
    if (!confirmed || !mounted) return;
    await ref.read(recurringNotifierProvider.notifier).removeRule(existing.id);
    if (mounted) {
      context.pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wallets = ref.watch(walletNotifierProvider).wallets;
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);
    final systemBottom = MediaQuery.paddingOf(context).bottom;

    if (wallets.isNotEmpty && _walletId == 0 && widget.existing == null) {
      _walletId = wallets.first.id;
    }

    final wallet = wallets.where((w) => w.id == _walletId).firstOrNull;
    final isExpense = _type == TransactionType.expense;
    return Scaffold(
      appBar: CustomAppBar(
        title: widget.existing == null ? l10n.recurringAdd : l10n.recurringEdit,
        actions: [
          if (widget.existing != null)
            IconButton(
              tooltip: l10n.dialogDeleteDelete,
              onPressed: _isSaving ? null : _delete,
              icon: Icon(
                Icons.delete_outline_rounded,
                color: AppColors.errorOnSurface(context),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppSwitch<TransactionType>(
                    value: _type,
                    onChange: (next) {
                      setState(() {
                        if (_type == next) return;
                        _type = next;
                        _category = null;
                        _subcategory = null;
                        _categoryError = null;
                      });
                    },
                    values: [
                      AppSwitchValue(
                        label: l10n.settingTranExpenses,
                        value: TransactionType.expense,
                      ),
                      AppSwitchValue(
                        label: l10n.settingTranIncome,
                        value: TransactionType.income,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (wallets.isNotEmpty)
                    DropdownButtonFormField<int>(
                      key: _walletKey,
                      isExpanded: true,
                      initialValue: wallet?.id,
                      decoration: InputDecoration(
                        labelText: l10n.walletLabel,
                        errorText: wallet == null ? _walletError : null,
                        border: const OutlineInputBorder(),
                      ),
                      items: [
                        for (final w in wallets)
                          DropdownMenuItem(
                            value: w.id,
                            child: Text(
                              '${w.name} (${w.currency?.code ?? ''})',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _walletId = val;
                            _walletError = null;
                          });
                        }
                      },
                    )
                  else
                    OutlinedButton.icon(
                      key: _walletKey,
                      onPressed: () => context.push('/wallet-form'),
                      icon: const Icon(Icons.add_rounded),
                      label: Text(l10n.settingWalletButtonAdd),
                    ),
                  const SizedBox(height: 12),
                  HeroAmountField(
                    key: _amountKey,
                    controller: _amountController,
                    focusNode: _amountFocus,
                    autofocus: false,
                    isExpense: isExpense,
                    accentColor: isExpense
                        ? AppColors.expenseAccent(context)
                        : AppColors.incomeOnSurface(context),
                    currencySymbol: wallet?.currency?.symbol,
                    errorText: _amountError,
                    onSubmitted: () => revealField(context, _categoryKey),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.categoriesTitle,
                    style: AppTextStyle.labelLg(color: onSurfaceVariant),
                  ),
                  const SizedBox(height: 8),
                  CategoryGridPicker(
                    key: _categoryKey,
                    type: _type,
                    selectedCategory: _category,
                    selectedSubcategory: _subcategory,
                    errorText: _categoryError,
                    onCategoryChanged: (cat) => setState(() {
                      _category = cat;
                      _subcategory = null;
                      _categoryError = null;
                    }),
                    onSubcategoryChanged: (sub) =>
                        setState(() => _subcategory = sub),
                  ),
                  const SizedBox(height: 12),
                  AppSwitch<RecurringFrequency>(
                    value: _frequency,
                    onChange: (next) => setState(() => _frequency = next),
                    values: [
                      AppSwitchValue(
                        label: l10n.tranRepeatWeekly,
                        value: RecurringFrequency.weekly,
                      ),
                      AppSwitchValue(
                        label: l10n.tranRepeatMonthly,
                        value: RecurringFrequency.monthly,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.event_outlined, size: 18),
                    label: Text(
                      l10n.recurringNextRun(
                        _nextRunDate.toFormat(
                          'dd MMM yyyy',
                          locale: Localizations.localeOf(context).toString(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _descController,
                    maxLength: 200,
                    decoration: InputDecoration(
                      labelText: l10n.settingTranDescription,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, systemBottom + 16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSaving || wallets.isEmpty
                    ? null
                    : () => _save(wallets),
                child: Text(l10n.settingTranSave),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
