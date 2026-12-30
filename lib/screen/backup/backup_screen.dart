import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/providers/settings_notifier.dart';
import 'package:pecunia/screen/backup/backup_controller.dart';
import 'package:pecunia/screen/backup/widgets/backup_local_section.dart';
import 'package:pecunia/screen/backup/widgets/backup_snack_listener.dart';
import 'package:pecunia/widgets/custom_app_bar.dart';

class BackupScreen extends ConsumerWidget {
  const BackupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    ref.watch(backupNotifierProvider);
    final stamp = ref
        .watch(sharedPreferencesProvider)
        .getInt(BackupNotifier.lastBackupKey);
    final systemBottom = MediaQuery.paddingOf(context).bottom;

    return BackupSnackListener(
      child: Scaffold(
        appBar: CustomAppBar(title: l10n.backupTitle),
        body: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16, 16, 16, systemBottom + 24),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.history),
                title: Text(l10n.uxBackup),
                subtitle: Text(
                  stamp == null
                      ? l10n.uxNoBackup
                      : MaterialLocalizations.of(context).formatFullDate(
                          DateTime.fromMillisecondsSinceEpoch(stamp),
                        ),
                ),
              ),
              const BackupLocalSection(),
            ],
          ),
        ),
      ),
    );
  }
}
