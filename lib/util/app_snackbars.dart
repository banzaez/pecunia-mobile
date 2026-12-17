import 'package:material_ui/material_ui.dart';
import 'package:pecunia/l10n/app_localizations.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_text_style.dart';

/// Standard floating snackbar with the app's typography and margins.
void showAppSnackBar(
  BuildContext context,
  String message, {
  SnackBarAction? action,
  double bottomMargin = 16,
  Color? backgroundColor,
  Color? textColor,
  Duration duration = const Duration(seconds: 4),
}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.clearSnackBars();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message, style: AppTextStyle.bodyMd(color: textColor)),
      behavior: SnackBarBehavior.floating,
      margin: EdgeInsets.fromLTRB(16, 0, 16, bottomMargin),
      duration: duration,
      backgroundColor: backgroundColor,
      action: action,
    ),
  );
}

void showAppUndoSnackBar(
  BuildContext context, {
  required String message,
  required VoidCallback onUndo,
  double bottomMargin = 16,
}) {
  showAppSnackBar(
    context,
    message,
    bottomMargin: bottomMargin,
    action: SnackBarAction(
      label: AppLocalizations.of(context).undoAction,
      onPressed: onUndo,
    ),
  );
}

void showAppErrorSnackBar(
  BuildContext context,
  String message, {
  double bottomMargin = 16,
}) {
  showAppSnackBar(
    context,
    message,
    bottomMargin: bottomMargin,
    backgroundColor: AppColors.errorContainer(context),
    textColor: AppColors.onErrorContainer(context),
  );
}

void showAppSuccessSnackBar(
  BuildContext context,
  String message, {
  double bottomMargin = 16,
}) {
  showAppSnackBar(
    context,
    message,
    bottomMargin: bottomMargin,
    backgroundColor: AppColors.incomeContainerColor(context),
    textColor: AppColors.onIncomeContainerColor(context),
  );
}
