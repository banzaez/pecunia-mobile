import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/models/recurring_rule.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_text_style.dart';
import 'package:pecunia/util/app_spaces.dart';

/// Bottom-sheet body that pops with a `(RecurringFrequency?,)` record.
class RepeatPickerSheet extends StatelessWidget {
  const RepeatPickerSheet({super.key, required this.currentFrequency});

  final RecurringFrequency? currentFrequency;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final options = <(RecurringFrequency?, String)>[
      (null, l10n.tranRepeatNone),
      (RecurringFrequency.weekly, l10n.tranRepeatWeekly),
      (RecurringFrequency.monthly, l10n.tranRepeatMonthly),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.tranRepeatLabel,
            textAlign: TextAlign.center,
            style: AppTextStyle.titleLg(),
          ),
          AppSpaces.v16,
          for (final (freq, label) in options)
            ListTile(
              shape: RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
              leading: Icon(
                freq == null ? Icons.block_rounded : Icons.repeat_rounded,
                color: currentFrequency == freq
                    ? AppColors.brandAccent(context)
                    : AppColors.neutralSecondary(context),
              ),
              title: Text(label, style: AppTextStyle.titleMd()),
              trailing: currentFrequency == freq
                  ? Icon(
                      Icons.check_rounded,
                      color: AppColors.brandAccent(context),
                    )
                  : null,
              onTap: () => Navigator.of(context).pop((freq,)),
            ),
        ],
      ),
    );
  }
}
