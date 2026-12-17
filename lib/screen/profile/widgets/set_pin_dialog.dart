import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/providers/app_lock_notifier.dart';
import 'package:pecunia/util/app_spaces.dart';

/// Pops with the new PIN string, or null when cancelled.
class SetPinDialog extends StatefulWidget {
  const SetPinDialog({super.key, required this.title, required this.l10n});

  final String title;
  final AppLocalizations l10n;

  @override
  State<SetPinDialog> createState() => _SetPinDialogState();
}

class _SetPinDialogState extends State<SetPinDialog> {
  final _pinController = TextEditingController();
  final _confirmController = TextEditingController();
  var _canSave = false;
  var _mismatch = false;

  @override
  void dispose() {
    _pinController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _onChanged() {
    final pin = _pinController.text.trim();
    final confirm = _confirmController.text.trim();
    final validPin = AppLockNotifier.pinPattern.hasMatch(pin);
    final mismatch = confirm.isNotEmpty && pin != confirm;
    final canSave = validPin && pin == confirm;
    if (canSave != _canSave || mismatch != _mismatch) {
      setState(() {
        _canSave = canSave;
        _mismatch = mismatch;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.appLockSetPinContent),
          AppSpaces.v16,
          TextField(
            controller: _pinController,
            obscureText: true,
            autocorrect: false,
            enableSuggestions: false,
            autofocus: true,
            maxLength: 12,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.appLockPinLabel,
              counterText: '',
              floatingLabelAlignment: FloatingLabelAlignment.center,
            ),
            onChanged: (_) => _onChanged(),
          ),
          AppSpaces.v12,
          TextField(
            controller: _confirmController,
            obscureText: true,
            autocorrect: false,
            enableSuggestions: false,
            maxLength: 12,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: l10n.backupPasswordConfirmLabel,
              counterText: '',
              errorText: _mismatch ? l10n.backupPasswordMismatchError : null,
              floatingLabelAlignment: FloatingLabelAlignment.center,
            ),
            onChanged: (_) => _onChanged(),
            onSubmitted: (_) {
              if (_canSave) {
                Navigator.of(context).pop(_pinController.text.trim());
              }
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.dialogDeleteCancel),
        ),
        TextButton(
          onPressed: _canSave
              ? () => Navigator.of(context).pop(_pinController.text.trim())
              : null,
          child: Text(l10n.appLockSavePin),
        ),
      ],
    );
  }
}
