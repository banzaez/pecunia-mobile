import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/currency.dart';
import 'package:pecunia/models/wallet.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/providers/sql_provider_ref.dart';
import 'package:pecunia/providers/transaction_notifier.dart';
import 'package:pecunia/providers/wallet_notifier.dart';
import 'package:pecunia/screen/main_shell/shortcuts.dart';
import 'package:pecunia/util/sql_fun.dart';
import 'package:pecunia/widgets/fields/currency_field.dart';
import 'package:pecunia/widgets/fields/number_field.dart';

class FirstSteps extends ConsumerStatefulWidget {
  const FirstSteps(this.wallet, {super.key});
  final Wallet wallet;
  @override
  ConsumerState<FirstSteps> createState() => _FirstStepsState();
}

class _FirstStepsState extends ConsumerState<FirstSteps> {
  final name = TextEditingController();
  final balance = NumberEditingController();
  late Currency? currency = widget.wallet.currency;
  final choices = <Shortcut>[];
  bool second = false, busy = false, failed = false;
  @override
  void dispose() {
    name.dispose();
    balance.dispose();
    super.dispose();
  }

  Future<void> finish() async {
    if (busy) return;
    setState(() => busy = true);
    try {
      final sql = ref.read(sqlProviderProvider);
      final id = widget.wallet.id;
      final amount = balance.number.toDouble();
      if (!amount.isFinite || amount < 0) throw RangeError('balance');
      await sql.database.transaction((txn) async {
        await txn.update(
          'wallets',
          {'name': name.text.trim(), 'currency': currency!.code},
          where: '_id=?',
          whereArgs: [id],
        );
        if (amount > 0) {
          await txn.rawInsert(
            'INSERT OR REPLACE INTO opening_balances(wallet_id,amount,created_at) VALUES(?,?,?)',
            [id, amount, fromDateTime(DateTime.now())],
          );
        }
      });
      if (!mounted) return;
      final items = {
        ...choices,
        Shortcut.analytics,
        Shortcut.lists,
      }.take(2).toList();
      await ref.read(shortcutsProvider.notifier).save(items);
      if (!mounted) return;
      await ref.read(walletNotifierProvider.notifier).refreshWallets();
      if (!mounted) return;
      await ref.read(transactionNotifierProvider.notifier).refreshAll();
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() {
          failed = true;
          busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return PopScope(
      canPop: !busy,
      child: AlertDialog(
        scrollable: true,
        title: Text(second ? l.uxTrack : l.settingWalletTitleAdd),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!second) ...[
              TextField(
                controller: name,
                maxLength: 100,
                decoration: InputDecoration(labelText: l.settingWalletName),
                onChanged: (_) => setState(() {}),
              ),
              CurrencyField(
                currency: currency,
                onChange: (c) => setState(() => currency = c),
              ),
              NumberField(
                controller: balance,
                labelText: l.uxOpening,
                suffixText: currency?.symbol,
                hintText: '0.00',
              ),
            ] else ...[
              Text('${l.uxNav} · 2'),
              for (final item in Shortcut.values)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(item.label(l)),
                  value: choices.contains(item),
                  onChanged:
                      busy || choices.length == 2 && !choices.contains(item)
                      ? null
                      : (v) => setState(() {
                          if (!choices.remove(item)) {
                            if (choices.length == 2) return;
                            choices.add(item);
                          }
                        }),
                ),
            ],
            if (failed) Text(l.uxFail),
          ],
        ),
        actions: [
          if (!busy)
            TextButton(
              onPressed: second
                  ? () {
                      choices.clear();
                      finish();
                    }
                  : () => Navigator.pop(context),
              child: Text(l.uxSkip),
            ),
          if (second && !busy)
            IconButton(
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: () => setState(() => second = false),
              icon: const BackButtonIcon(),
            ),
          FilledButton(
            onPressed: busy || name.text.trim().isEmpty || currency == null
                ? null
                : second
                ? finish
                : () => setState(() => second = true),
            child: Text(
              second
                  ? l.transferDone
                  : MaterialLocalizations.of(context).continueButtonLabel,
            ),
          ),
        ],
      ),
    );
  }
}

class GestureHint extends ConsumerStatefulWidget {
  const GestureHint({super.key});
  @override
  ConsumerState<GestureHint> createState() => _GestureHintState();
}

class _GestureHintState extends ConsumerState<GestureHint> {
  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(sharedPreferencesProvider);
    if (prefs.getBool('hint.shortcuts') == true) return const SizedBox.shrink();
    return ListTile(
      title: Text(
        AppLocalizations.of(context).uxHint,
        style: Theme.of(context).textTheme.bodySmall,
      ),
      trailing: CloseButton(
        onPressed: () {
          prefs.setBool('hint.shortcuts', true);
          setState(() {});
        },
      ),
    );
  }
}
