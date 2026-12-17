import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';

/// Pops with true when [verify] accepts the entered PIN.
class VerifyPinDialog extends StatefulWidget {
  const VerifyPinDialog({
    super.key,
    required this.title,
    required this.l10n,
    required this.verify,
  });

  final String title;
  final AppLocalizations l10n;
  final Future<bool> Function(String pin) verify;

  @override
  State<VerifyPinDialog> createState() => _VerifyPinDialogState();
}

class _VerifyPinDialogState extends State<VerifyPinDialog> {
  final _pinController = TextEditingController();
  var _checking = false;
  String? _error;

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final pin = _pinController.text.trim();
    if (_checking || pin.isEmpty) return;
    setState(() {
      _checking = true;
      _error = null;
    });
    final ok = await widget.verify(pin);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _checking = false;
        _error = widget.l10n.appLockPinError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _pinController,
        obscureText: true,
        autocorrect: false,
        enableSuggestions: false,
        autofocus: true,
        maxLength: 12,
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(
          labelText: l10n.appLockPinLabel,
          counterText: '',
          errorText: _error,
          floatingLabelAlignment: FloatingLabelAlignment.center,
        ),
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: _checking ? null : () => Navigator.of(context).pop(false),
          child: Text(l10n.dialogDeleteCancel),
        ),
        TextButton(
          onPressed: _checking ? null : _submit,
          child: Text(l10n.appLockUnlock),
        ),
      ],
    );
  }
}
