import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';

/// Dialog result: a new rate value, a reset to market, or null on cancel.
sealed class EditRateResult {
  const EditRateResult();
}

class EditRateValue extends EditRateResult {
  const EditRateValue(this.rate);

  final double rate;
}

class EditRateReset extends EditRateResult {
  const EditRateReset();
}

class EditRateDialog extends StatefulWidget {
  const EditRateDialog({
    super.key,
    required this.code,
    required this.baseCode,
    required this.initialText,
    required this.hintText,
    required this.hasCustom,
  });

  final String code;
  final String baseCode;
  final String initialText;
  final String? hintText;
  final bool hasCustom;

  @override
  State<EditRateDialog> createState() => EditRateDialogState();
}

class EditRateDialogState extends State<EditRateDialog> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit(AppLocalizations l10n) {
    final trimmed = _controller.text.trim();
    final parsed = double.tryParse(trimmed.replaceAll(',', '.'));
    if (parsed == null || !parsed.isFinite || parsed <= 0) {
      setState(() => _errorText = l10n.currencyRatesInvalidError);
      return;
    }
    Navigator.of(context).pop(EditRateValue(parsed));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.currencyRatesEditTitle(widget.code, widget.baseCode)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
            ],
            onChanged: (_) {
              if (_errorText != null) {
                setState(() => _errorText = null);
              }
            },
            onSubmitted: (_) => _submit(l10n),
            decoration: InputDecoration(
              prefixText: '1 ${widget.code} = ',
              suffixText: ' ${widget.baseCode}',
              errorText: _errorText,
              border: const OutlineInputBorder(),
            ),
          ),
          if (widget.hintText != null) ...[
            const SizedBox(height: 8),
            Text(
              widget.hintText!,
              style: AppTextStyle.bodySm(
                color: AppColors.onSurfaceVariant(context),
              ),
            ),
          ],
        ],
      ),
      actions: [
        if (widget.hasCustom)
          TextButton(
            onPressed: () => Navigator.of(context).pop(const EditRateReset()),
            child: Text(l10n.currencyRatesUseDefault),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: Text(l10n.dialogDeleteCancel),
        ),
        TextButton(
          onPressed: () => _submit(l10n),
          child: Text(l10n.settingTranSave),
        ),
      ],
    );
  }
}
