import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/screen/backup/backup_controller.dart';
import 'package:pecunia/screen/backup/widgets/backup_password_dialog.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/widgets/dialogs/confirm_delete_dialog.dart';

class BackupLocalSection extends ConsumerWidget {
  const BackupLocalSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(backupNotifierProvider);
    final isBusy = state.isLoading;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final onSurface = AppColors.onSurface(context);
    final onSurfaceVariant = AppColors.onSurfaceVariant(context);
    final primary = AppColors.primary(context);
    final outlineVariant = AppColors.outlineVariant(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Local Database Info Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: outlineVariant),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.incomeContainerColor(context),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.storage_rounded,
                  color: AppColors.onIncomeContainerColor(context),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.backupFilename,
                      style: AppTextStyle.bodySm(color: onSurfaceVariant),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      state.filename.isEmpty ? '—' : state.filename,
                      style: AppTextStyle.monoTitleMd(color: onSurface),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow(context),
                  borderRadius: BorderRadius.circular(9999),
                  border: Border.all(color: outlineVariant),
                ),
                child: Text(
                  '${state.sizeKb} KB',
                  style: AppTextStyle.monoSm(color: onSurface),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 1. Encrypted Backup Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.expenseContainerColor(context),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.enhanced_encryption_outlined,
                      color: AppColors.onExpenseContainerColor(context),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.backupArchiving,
                          style: AppTextStyle.titleMd(color: onSurface),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.backupDescription,
                          style: AppTextStyle.bodySm(color: onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                onPressed: isBusy
                    ? null
                    : () => _archiveWithPassword(context, ref),
                icon: const Icon(Icons.archive_outlined, size: 18),
                label: Text(l10n.backupArchiving),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 2. Restore from file Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow(context),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.restore_page_outlined,
                      color: primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.backupRecovery,
                          style: AppTextStyle.titleMd(color: onSurface),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.backupRestoreConfirmContent,
                          style: AppTextStyle.bodySm(color: onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  backgroundColor: AppColors.surfaceContainerLow(context),
                  foregroundColor: onSurface,
                  shape: const StadiumBorder(),
                  side: BorderSide(color: outlineVariant),
                ),
                onPressed: isBusy
                    ? null
                    : () => _confirmAndRecover(context, ref),
                icon: Icon(Icons.upload_file_outlined, size: 18, color: primary),
                label: Text(
                  l10n.backupRecovery,
                  style: AppTextStyle.labelLg(color: onSurface),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 3. Export CSV Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: outlineVariant),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.incomeContainerColor(context),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.table_view_outlined,
                  color: AppColors.onIncomeContainerColor(context),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.backupExportCsv,
                  style: AppTextStyle.titleMd(color: onSurface),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.surfaceContainerLow(context),
                  foregroundColor: onSurface,
                  shape: const StadiumBorder(),
                  side: BorderSide(color: outlineVariant),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                ),
                onPressed: isBusy
                    ? null
                    : () => ref
                        .read(backupNotifierProvider.notifier)
                        .exportCsv(l10n),
                child: Text(
                  l10n.backupExportCsv,
                  style: AppTextStyle.labelMd(color: onSurface),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // 4. Import CSV Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: outlineVariant),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow(context),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.file_upload_outlined,
                  color: primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.backupImportCsv,
                  style: AppTextStyle.titleMd(color: onSurface),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.surfaceContainerLow(context),
                  foregroundColor: onSurface,
                  shape: const StadiumBorder(),
                  side: BorderSide(color: outlineVariant),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                ),
                onPressed: isBusy
                    ? null
                    : () => _confirmAndImportCsv(context, ref),
                child: Text(
                  l10n.backupImportCsv,
                  style: AppTextStyle.labelMd(color: onSurface),
                ),
              ),
            ],
          ),
        ),
        if (isBusy) ...[
          const SizedBox(height: 20),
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

  Future<void> _confirmAndImportCsv(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final notifier = ref.read(backupNotifierProvider.notifier);
    final preview = await notifier.pickAndParseCsv();
    if (preview == null || !context.mounted) return;

    if (preview.rows.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.backupCsvEmpty),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final parts = <String>[
      l10n.backupCsvPreviewCount(preview.rows.length),
      if (preview.newWalletNames.isNotEmpty)
        l10n.backupCsvPreviewNewWallets(preview.newWalletNames.join(', ')),
      if (preview.skippedCount > 0)
        l10n.backupCsvPreviewSkipped(preview.skippedCount),
    ];

    final confirmed = await showConfirmDialog(
      context,
      title: l10n.backupImportCsv,
      content: parts.join('\n'),
      confirmLabel: l10n.backupImportCsvAction,
      cancelLabel: l10n.dialogDeleteCancel,
      confirmColor: AppColors.primary(context),
    );
    if (confirmed == true && context.mounted) {
      await notifier.importCsvPreview(preview, l10n);
    }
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
          onPasswordRequired: () async {
            if (!context.mounted) return null;
            return showBackupPasswordDialog(context, isCreate: false);
          },
        );
  }
}
