import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/screen/wallet_form/wallet_form_arguments.dart';
import 'package:pecunia/styles/app_border_style.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/util/sheet_save.dart';
import 'package:pecunia/widgets/dialogs/confirm_delete_dialog.dart';
import 'package:pecunia/widgets/fields/base_field.dart';
import 'package:pecunia/widgets/fields/currency_field.dart';
import 'package:pecunia/widgets/setting_wallet/setting_wallet_controller.dart';

class WalletFormScreen extends ConsumerStatefulWidget {
  const WalletFormScreen({super.key, required this.args});

  final WalletFormArguments args;

  @override
  ConsumerState<WalletFormScreen> createState() => _WalletFormScreenState();
}

class _WalletFormScreenState extends ConsumerState<WalletFormScreen> {
  late SettingWalletController _ctrl;
  final FocusNode _descriptionFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _ctrl = SettingWalletController(
      wallet: widget.args.wallet,
      defaultCurrency: widget.args.defaultCurrency,
    );
  }

  @override
  void dispose() {
    _descriptionFocus.dispose();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isCreating = widget.args.wallet == null;
    final walletsCount = ref.watch(
      walletNotifierProvider.select((s) => s.wallets.length),
    );
    final canDelete = !isCreating && walletsCount > 1;
    final title = isCreating
        ? l10n.settingWalletTitleAdd
        : l10n.settingWalletTitleUpdate;
    final brightness = Theme.of(context).brightness;

    return ListenableBuilder(
      listenable: _ctrl,
      builder: (context, _) => Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: () => context.pop(),
          ),
          centerTitle: true,
          title: Text(title, style: Theme.of(context).textTheme.titleMedium),
          actions: [
            if (canDelete)
              IconButton(
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.errorOnSurface(context),
                ),
                tooltip: l10n.dialogDeleteDelete,
                onPressed: _delete,
              ),
          ],
        ),
        body: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BaseField(
                  controller: _ctrl.nameController,
                  labelText: l10n.settingWalletName,
                  errorText: _ctrl.errorName,
                  autofocus: isCreating,
                  textInputAction: TextInputAction.next,
                  onFieldSubmitted: (_) => _descriptionFocus.requestFocus(),
                ),
                AppSpaces.v16,
                BaseField(
                  focusNode: _descriptionFocus,
                  controller: _ctrl.descriptionController,
                  labelText: l10n.settingWalletDescription,
                  minLines: 1,
                  maxLines: 3,
                  textInputAction: TextInputAction.done,
                ),
                AppSpaces.v20,
                Text(
                  l10n.settingWalletCurrency,
                  style: AppTextStyle.text12w600(
                    color: AppColors.neutralSecondary(context),
                  ),
                ),
                const SizedBox(height: 6),
                CurrencyField(
                  semanticLabel: l10n.settingWalletCurrency,
                  onChange: (value) => _ctrl.currency = value,
                  currency: _ctrl.currency,
                  errorText: _ctrl.errorCurrency,
                ),
                AppSpaces.v24,
                Material(
                  color: AppBorderStyle.fillColor(brightness),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: AppBorderStyle.borderColor(brightness),
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: Text(
                          l10n.settingWalletShowBalance,
                          style: AppTextStyle.text14w600(),
                        ),
                        value: _ctrl.showBalance,
                        onChanged: (value) => _ctrl.showBalance = value,
                      ),
                      Divider(
                        height: 1,
                        thickness: 0.5,
                        color: AppBorderStyle.borderColor(brightness),
                      ),
                      SwitchListTile(
                        title: Text(
                          l10n.settingWalletIsRoundUp,
                          style: AppTextStyle.text14w600(),
                        ),
                        value: _ctrl.isRoundUp,
                        onChanged: (value) => _ctrl.isRoundUp = value,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minWidth: double.infinity,
                minHeight: 50,
              ),
              child: ElevatedButton(
                onPressed: _save,
                child: Text(l10n.settingWalletButtonSave),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _delete() async {
    final wallet = widget.args.wallet;
    if (wallet == null) return;
    final confirmed = await showConfirmDeleteDialog(context);
    if (!confirmed || !mounted) return;
    await ref.read(walletNotifierProvider.notifier).deleteSQL(wallet.id);
    if (!mounted) return;
    if (ref.read(walletNotifierProvider).error == null) {
      context.pop(true);
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);

    await saveSheetAndPop(
      context: context,
      validate: () => _ctrl.isOk(
        l10n.settingWalletErrorName,
        l10n.settingWalletErrorCurrency,
      ),
      applyChanges: () {},
      persist: () async {
        final updated = _ctrl.buildWallet();
        final notifier = ref.read(walletNotifierProvider.notifier);
        if (updated.id == 0) {
          await notifier.addSQL(updated);
        } else {
          await notifier.updateSQL(updated);
        }
      },
      hasError: () => ref.read(walletNotifierProvider).error != null,
      popResult: true,
    );
  }
}
