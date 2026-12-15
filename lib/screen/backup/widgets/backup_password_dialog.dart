import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_spaces.dart';

Future<String?> showBackupPasswordDialog(
  BuildContext context, {
  required bool isCreate,
}) => showDialog<String>(
  context: context,
  builder: (ctx) => _BackupPasswordDialog(isCreate: isCreate),
);

class _BackupPasswordDialog extends StatefulWidget {
  const _BackupPasswordDialog({required this.isCreate});

  final bool isCreate;

  @override
  State<_BackupPasswordDialog> createState() => _BackupPasswordDialogState();
}

class _BackupPasswordDialogState extends State<_BackupPasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() != true) return;
    Navigator.of(context).pop(_passwordController.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final secondary = AppColors.neutralSecondary(context);

    return AlertDialog(
      title: Text(
        widget.isCreate
            ? l10n.backupPasswordCreateTitle
            : l10n.backupPasswordRestoreTitle,
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.isCreate
                  ? l10n.backupPasswordCreateHint
                  : l10n.backupPasswordRestoreHint,
              style: AppTextStyle.text14w400(color: secondary),
            ),
            AppSpaces.v16,
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              autocorrect: false,
              enableSuggestions: false,
              autofocus: true,
              textInputAction: widget.isCreate
                  ? TextInputAction.next
                  : TextInputAction.done,
              onFieldSubmitted: widget.isCreate ? null : (_) => _submit(),
              decoration: InputDecoration(
                labelText: l10n.backupPasswordLabel,
                suffixIcon: IconButton(
                  onPressed: () => setState(
                    () => _obscurePassword = !_obscurePassword,
                  ),
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return l10n.backupPasswordEmptyError;
                }
                if (widget.isCreate && value.length < 8) {
                  return '${l10n.backupPasswordLabel}: ≥ 8';
                }
                return null;
              },
            ),
            if (widget.isCreate) ...[
              AppSpaces.v12,
              TextFormField(
                controller: _confirmController,
                obscureText: _obscureConfirm,
                autocorrect: false,
                enableSuggestions: false,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: l10n.backupPasswordConfirmLabel,
                  suffixIcon: IconButton(
                    onPressed: () => setState(
                      () => _obscureConfirm = !_obscureConfirm,
                    ),
                    icon: Icon(
                      _obscureConfirm
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
                ),
                validator: (value) {
                  if (value != _passwordController.text) {
                    return l10n.backupPasswordMismatchError;
                  }
                  return null;
                },
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.dialogDeleteCancel, style: AppTextStyle.text16w600()),
        ),
        TextButton(
          onPressed: _submit,
          child: Text(
            l10n.backupPasswordSubmit,
            style: AppTextStyle.text16w600(
              color: AppColors.accentOnSurface(context),
            ),
          ),
        ),
      ],
    );
  }
}
