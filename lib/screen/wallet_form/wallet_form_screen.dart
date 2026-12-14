import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/screen/wallet_form/wallet_form_arguments.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/util/sheet_save.dart';
import 'package:pecunia/widgets/fields/app_switch.dart';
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
    final title = isCreating
        ? l10n.settingWalletTitleAdd
        : l10n.settingWalletTitleUpdate;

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
                AppSpaces.v16,
                CurrencyField(
                  onChange: (value) => _ctrl.currency = value,
                  currency: _ctrl.currency,
                  errorText: _ctrl.errorCurrency,
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.settingWalletCurrency,
                  textAlign: TextAlign.center,
                ),
                AppSpaces.v24,
                Center(
                  child: AppSwitch<bool>(
                    onChange: (value) => _ctrl.showBalance = value,
                    values: [
                      AppSwitchValue(label: l10n.no, value: false),
                      AppSwitchValue(label: l10n.yes, value: true),
                    ],
                    value: _ctrl.showBalance,
                    width: 256,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.settingWalletShowBalance,
                  textAlign: TextAlign.center,
                ),
                AppSpaces.v20,
                Center(
                  child: AppSwitch<bool>(
                    onChange: (value) => _ctrl.isRoundUp = value,
                    values: [
                      AppSwitchValue(label: l10n.no, value: false),
                      AppSwitchValue(label: l10n.yes, value: true),
                    ],
                    value: _ctrl.isRoundUp,
                    width: 256,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.settingWalletIsRoundUp,
                  textAlign: TextAlign.center,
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
                child: Text(l10n.settingWalletButtonSave),
              ),
            ),
          ),
        ),
      ),
    );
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
