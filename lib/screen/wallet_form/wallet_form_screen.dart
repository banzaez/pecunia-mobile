import 'package:pecunia/util/app_snackbars.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/screen/home/widgets/home_header_button.dart';
import 'package:pecunia/screen/wallet_form/wallet_form_arguments.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/util/reveal_field.dart';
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
  final _nameKey = GlobalKey();
  final _currencyKey = GlobalKey();
  final _nameFocus = FocusNode();
  late SettingWalletController _ctrl;
  final FocusNode _descriptionFocus = FocusNode();
  late final Future<bool> _hasData;
  var _isSaving = false;

  @override
  void initState() {
    super.initState();
    final wallet = widget.args.wallet;
    _hasData = wallet?.currency == null
        ? Future.value(false)
        : ref.read(sqlProviderProvider).wallets.hasData(wallet!.id);
    _ctrl = SettingWalletController(
      wallet: widget.args.wallet,
      defaultCurrency: widget.args.defaultCurrency,
    );
  }

  @override
  void dispose() {
    _nameFocus.dispose();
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

    return ListenableBuilder(
      listenable: _ctrl,
      builder: (context, _) => Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          toolbarHeight: 64,
          leadingWidth: 64,
          leading: Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Center(
              child: HomeHeaderButton(
                icon: Icons.arrow_back_rounded,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => context.pop(),
              ),
            ),
          ),
          centerTitle: true,
          title: Text(
            title,
            style: AppTextStyle.titleLg(color: AppColors.onSurface(context)),
          ),
          actions: [
            if (canDelete)
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: HomeHeaderButton(
                    icon: Icons.delete_outline_rounded,
                    tooltip: l10n.dialogDeleteDelete,
                    iconColor: AppColors.errorOnSurface(context),
                    onPressed: _delete,
                  ),
                ),
              ),
          ],
        ),
        body: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BaseField(
                  key: _nameKey,
                  focusNode: _nameFocus,
                  controller: _ctrl.nameController,
                  labelText: l10n.settingWalletName,
                  errorText: _ctrl.errorName,
                  autofocus: isCreating,
                  textInputAction: TextInputAction.next,
                  onFieldSubmitted: (_) => _descriptionFocus.requestFocus(),
                ),
                AppSpaces.v12,
                BaseField(
                  focusNode: _descriptionFocus,
                  controller: _ctrl.descriptionController,
                  labelText: l10n.settingWalletDescription,
                  minLines: 1,
                  maxLines: 3,
                  textInputAction: TextInputAction.done,
                ),
                AppSpaces.v16,
                Text(
                  l10n.settingWalletCurrency,
                  style: AppTextStyle.labelMd(
                    color: AppColors.onSurfaceVariant(context),
                  ),
                ),
                const SizedBox(height: 8),
                FutureBuilder<bool>(
                  future: _hasData,
                  builder: (context, snapshot) {
                    if (widget.args.wallet?.currency != null &&
                        snapshot.data != false) {
                      final c = widget.args.wallet!.currency!;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.lock_outline),
                        title: Text(c.code),
                        subtitle: Text(
                          snapshot.hasError
                              ? l10n.uxFail
                              : snapshot.hasData
                              ? l10n.walletCurrencyLocked
                              : '…',
                        ),
                      );
                    }
                    return CurrencyField(
                      key: _currencyKey,
                      semanticLabel: l10n.settingWalletCurrency,
                      onChange: (value) => _ctrl.currency = value,
                      currency: _ctrl.currency,
                      errorText: _ctrl.errorCurrency,
                    );
                  },
                ),
                AppSpaces.v20,
                Material(
                  color: AppColors.surfaceContainerLowest(context),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppRadius.lgAll,
                    side: BorderSide(color: AppColors.outlineVariant(context)),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      SwitchListTile(
                        title: Text(
                          l10n.settingWalletShowBalance,
                          style: AppTextStyle.titleMd(
                            color: AppColors.onSurface(context),
                          ),
                        ),
                        activeTrackColor: AppColors.primary(context),
                        value: _ctrl.showBalance,
                        onChanged: (value) => _ctrl.showBalance = value,
                      ),
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: AppColors.outlineVariant(context),
                      ),
                      SwitchListTile(
                        title: Text(
                          l10n.settingWalletIsRoundUp,
                          style: AppTextStyle.titleMd(
                            color: AppColors.onSurface(context),
                          ),
                        ),
                        activeTrackColor: AppColors.secondary(context),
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
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: AppColors.surface(context).withValues(alpha: 0.95),
            border: Border(
              top: BorderSide(color: AppColors.outlineVariant(context)),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minWidth: double.infinity,
                  minHeight: 50,
                ),
                child: ElevatedButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.check_rounded, size: 20),
                  label: Text(l10n.settingWalletButtonSave),
                ),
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
    final l = AppLocalizations.of(context);
    await ref
        .read(walletNotifierProvider.notifier)
        .deleteSQL(
          wallet.id,
          registerUndo: prepareUndoNotice(
            context,
            '${l.undoDeleted} · ${wallet.name}',
            bottomMargin: 100,
          ),
        );
    if (!mounted) return;
    if (ref.read(walletNotifierProvider).error == null) {
      context.pop(true);
    }
  }

  Future<void> _save() async {
    if (_isSaving) return;
    _isSaving = true;
    try {
      final l10n = AppLocalizations.of(context);

      await saveSheetAndPop(
        context: context,
        validate: () {
          final valid = _ctrl.isOk(
            l10n.settingWalletErrorName,
            l10n.settingWalletErrorCurrency,
          );
          if (_ctrl.errorName != null) {
            revealField(context, _nameKey, focus: _nameFocus);
          } else if (_ctrl.errorCurrency != null) {
            revealField(context, _currencyKey);
          }
          return valid;
        },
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
        hasError: () {
          if (!mounted) return true;
          if (ref.read(walletNotifierProvider).error == null) return false;
          showAppSnackBar(context, l10n.uxFail);
          return true;
        },
        popResult: true,
      );
    } finally {
      _isSaving = false;
    }
  }
}
