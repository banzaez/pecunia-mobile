import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/screen/backup/backup_controller.dart';
import 'package:pecunia/screen/backup/widgets/backup_password_dialog.dart';
import 'package:pecunia/styles/app_border_style.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_spaces.dart';
import 'package:pecunia/widgets/dialogs/confirm_delete_dialog.dart';

class BackupLocalSection extends ConsumerWidget {
  const BackupLocalSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(backupNotifierProvider);
    final isBusy = state.isLoading;
    final brightness = Theme.of(context).brightness;
    final accent = AppColors.accentOnSurface(context);
    final secondary = AppColors.neutralSecondary(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.storage_rounded, color: accent, size: 40),
          ),
        ),
        AppSpaces.v16,
        Text(
          l10n.backupDescription,
          style: AppTextStyle.text14w400(color: secondary),
          textAlign: TextAlign.center,
        ),
        AppSpaces.v24,
        Container(
          decoration: BoxDecoration(
            color: AppBorderStyle.fillColor(brightness),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppBorderStyle.borderColor(brightness)),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _InfoRow(label: l10n.backupFilename, value: state.filename),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Divider(
                  height: 1,
                  thickness: 0.5,
                  color: AppBorderStyle.borderColor(brightness),
                ),
              ),
              _InfoRow(label: l10n.backupSize, value: '${state.sizeKb} KB'),
            ],
          ),
        ),
        AppSpaces.v24,
        ElevatedButton.icon(
          onPressed: isBusy ? null : () => _archiveWithPassword(context, ref),
          icon: const Icon(Icons.download_rounded, size: 20),
          label: Text(l10n.backupArchiving),
        ),
        AppSpaces.v12,
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            side: BorderSide(color: AppBorderStyle.borderColor(brightness)),
          ),
          onPressed: isBusy ? null : () => _confirmAndRecover(context, ref),
          icon: const Icon(Icons.restore_rounded, size: 20),
          label: Text(l10n.backupRecovery),
        ),
        AppSpaces.v12,
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            side: BorderSide(color: AppBorderStyle.borderColor(brightness)),
          ),
          onPressed: isBusy
              ? null
              : () => ref.read(backupNotifierProvider.notifier).exportCsv(l10n),
          icon: const Icon(Icons.table_chart_outlined, size: 20),
          label: Text(l10n.backupExportCsv),
        ),
        if (isBusy) ...[
          AppSpaces.v20,
          const Center(child: CircularProgressIndicator()),
        ],
      ],
    );
  }

  Future<void> _archiveWithPassword(BuildContext context, WidgetRef ref) async {
    final password = await showBackupPasswordDialog(context, isCreate: true);
    if (password == null || password.isEmpty) return;
    await ref
        .read(backupNotifierProvider.notifier)
        .archiving(password: password);
  }

  Future<void> _confirmAndRecover(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.backupRestoreConfirmTitle,
      content: l10n.backupRestoreConfirmContent,
      confirmLabel: l10n.backupRestoreConfirmAction,
      cancelLabel: l10n.dialogDeleteCancel,
      confirmColor: AppColors.errorOnSurface(context),
    );
    if (confirmed != true || !context.mounted) return;
    await ref.read(backupNotifierProvider.notifier).recovery(
      onPasswordRequired: () =>
          showBackupPasswordDialog(context, isCreate: false),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        label,
        style: AppTextStyle.text14w400(
          color: AppColors.neutralSecondary(context),
        ),
      ),
      AppSpaces.h12,
      Flexible(
        child: Text(
          value.isEmpty ? '—' : value,
          style: AppTextStyle.text14w600(),
          textAlign: TextAlign.end,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );
}
