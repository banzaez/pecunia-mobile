import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/shopping_list.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/amount_expression_parser.dart';
import 'package:pecunia/util/app_haptics.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/util/reveal_field.dart';
import 'package:pecunia/widgets/app_bottom_sheet.dart';
import 'package:pecunia/widgets/fields/number_field.dart';

class ShoppingListFormResult {
  const ShoppingListFormResult({
    required this.title,
    this.walletId,
    this.budgetLimit,
  });

  final String title;
  final int? walletId;
  final double? budgetLimit;
}

Future<ShoppingListFormResult?> showShoppingListFormSheet(
  BuildContext context, {
  ShoppingList? existing,
}) {
  return appBottomSheet<ShoppingListFormResult>(
    context,
    _ShoppingListFormBody(existing: existing),
  );
}

class _ShoppingListFormBody extends ConsumerStatefulWidget {
  const _ShoppingListFormBody({this.existing});

  final ShoppingList? existing;

  @override
  ConsumerState<_ShoppingListFormBody> createState() =>
      _ShoppingListFormBodyState();
}

class _ShoppingListFormBodyState extends ConsumerState<_ShoppingListFormBody> {
  late final TextEditingController _titleCtrl;
  late final NumberEditingController _limitCtrl;
  int? _walletId;
  final _titleKey = GlobalKey();
  final _limitKey = GlobalKey();
  String? _titleError;
  String? _limitError;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.existing?.title ?? '');
    _limitCtrl = NumberEditingController();
    final existingLimit = widget.existing?.budgetLimit;
    if (existingLimit != null && existingLimit > 0) {
      _limitCtrl.text = AmountExpressionParser.formatResult(existingLimit);
    }
    final activeWalletId = ref.read(transactionNotifierProvider).walletId;
    final wallets = ref.read(walletNotifierProvider).wallets;
    _walletId = widget.existing != null
        ? widget.existing!.walletId
        : activeWalletId > 0
        ? activeWalletId
        : wallets.firstOrNull?.id;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _limitCtrl.dispose();
    super.dispose();
  }

  void _submit(int? resolvedWalletId) {
    final l10n = AppLocalizations.of(context);
    final title = _titleCtrl.text.trim();
    final limitRaw = _limitCtrl.text.trim();
    final parsedLimit = limitRaw.isEmpty ? null : _limitCtrl.completeAmount;

    String? nextTitleError;
    String? nextLimitError;
    if (title.isEmpty) {
      nextTitleError = l10n.shoppingListTitleRequired;
    }
    if (limitRaw.isNotEmpty && (parsedLimit == null || parsedLimit <= 0)) {
      nextLimitError = l10n.shoppingItemInvalidNumber;
    }
    if (nextTitleError != null || nextLimitError != null) {
      setState(() {
        _titleError = nextTitleError;
        _limitError = nextLimitError;
      });
      revealField(context, nextTitleError != null ? _titleKey : _limitKey);
      return;
    }

    AppHaptics.light();
    Navigator.of(context).pop(
      ShoppingListFormResult(
        title: title,
        walletId: resolvedWalletId,
        budgetLimit: parsedLimit,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wallets = ref.watch(walletNotifierProvider.select((s) => s.wallets));
    Wallet? selectedWallet;
    for (final w in wallets) {
      if (w.id == _walletId) {
        selectedWallet = w;
        break;
      }
    }
    final currencySymbol = selectedWallet?.currency?.symbol ?? '';

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.existing == null
                ? l10n.shoppingListCreateTitle
                : l10n.shoppingListEditTitle,
            textAlign: TextAlign.center,
            style: AppTextStyle.titleLg(color: AppColors.onSurface(context)),
          ),
          AppSpaces.v16,
          TextField(
            key: _titleKey,
            controller: _titleCtrl,
            autofocus: widget.existing == null,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            onChanged: (_) {
              if (_titleError != null) {
                setState(() => _titleError = null);
              }
            },
            decoration: InputDecoration(
              labelText: l10n.shoppingListNameLabel,
              hintText: l10n.shoppingListNameHint,
              errorText: _titleError,
              filled: true,
              fillColor: AppColors.surfaceContainerLow(context),
              border: OutlineInputBorder(
                borderRadius: AppRadius.mdAll,
                borderSide: BorderSide(
                  color: AppColors.outlineVariant(context),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: AppRadius.mdAll,
                borderSide: BorderSide(
                  color: AppColors.outlineVariant(context),
                ),
              ),
            ),
          ),
          AppSpaces.v12,
          TextField(
            key: _limitKey,
            controller: _limitCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,+\-*/×÷− ]')),
            ],
            textInputAction: TextInputAction.done,
            onChanged: (_) {
              if (_limitError != null) {
                setState(() => _limitError = null);
              }
            },
            onSubmitted: (_) => _submit(selectedWallet?.id),
            decoration: InputDecoration(
              labelText: l10n.shoppingListLimitLabel,
              hintText: l10n.shoppingListLimitHint,
              errorText: _limitError,
              suffixText: currencySymbol.isNotEmpty ? currencySymbol : null,
              filled: true,
              fillColor: AppColors.surfaceContainerLow(context),
              border: OutlineInputBorder(
                borderRadius: AppRadius.mdAll,
                borderSide: BorderSide(
                  color: AppColors.outlineVariant(context),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: AppRadius.mdAll,
                borderSide: BorderSide(
                  color: AppColors.outlineVariant(context),
                ),
              ),
            ),
          ),
          if (wallets.isNotEmpty) ...[
            AppSpaces.v12,
            DropdownButtonFormField<int>(
              initialValue: selectedWallet?.id ?? 0,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: l10n.shoppingListWalletLabel,
                filled: true,
                fillColor: AppColors.surfaceContainerLow(context),
                border: OutlineInputBorder(
                  borderRadius: AppRadius.mdAll,
                  borderSide: BorderSide(
                    color: AppColors.outlineVariant(context),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: AppRadius.mdAll,
                  borderSide: BorderSide(
                    color: AppColors.outlineVariant(context),
                  ),
                ),
              ),
              items: [
                DropdownMenuItem<int>(
                  value: 0,
                  child: Text(l10n.shoppingNoWallet),
                ),
                for (final w in wallets)
                  DropdownMenuItem<int>(
                    value: w.id,
                    child: Text(
                      [w.name, ?w.currency?.code].join(' · '),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (value) {
                setState(() => _walletId = value == 0 ? null : value);
              },
            ),
          ],
          AppSpaces.v20,
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              backgroundColor: AppColors.primary(context),
              foregroundColor: AppColors.onPrimary(context),
              shape: const StadiumBorder(),
            ),
            onPressed: () => _submit(selectedWallet?.id),
            child: Text(
              l10n.settingTranSave,
              style: AppTextStyle.titleMd(color: AppColors.onPrimary(context)),
            ),
          ),
        ],
      ),
    );
  }
}
