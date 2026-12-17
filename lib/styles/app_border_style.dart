import 'package:material_ui/material_ui.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';

abstract class AppBorderStyle {
  static const borderRadius = BorderRadius.all(Radius.circular(AppRadius.lg));

  static const contentPadding = EdgeInsets.symmetric(
    vertical: 14,
    horizontal: 16,
  );

  static Color borderColor(Brightness brightness) =>
      brightness == Brightness.dark
      ? AppColors.darkOutlineVariant
      : AppColors.lightOutlineVariant;

  static Color fillColor(Brightness brightness) => brightness == Brightness.dark
      ? AppColors.darkSurfaceContainerLowest
      : AppColors.lightSurfaceContainerLowest;

  static OutlineInputBorder outline(
    Brightness brightness, {
    Color? color,
    double width = 1,
  }) => OutlineInputBorder(
    borderRadius: borderRadius,
    borderSide: BorderSide(
      color: color ?? borderColor(brightness),
      width: width,
    ),
  );

  static InputDecorationTheme decorationTheme(Brightness brightness) {
    final enabled = borderColor(brightness);
    final isDark = brightness == Brightness.dark;
    final focusColor = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
    final errorColor = isDark ? AppColors.darkError : AppColors.lightError;
    return InputDecorationTheme(
      errorMaxLines: 3,
      alignLabelWithHint: true,
      contentPadding: contentPadding,
      filled: true,
      fillColor: fillColor(brightness),
      border: outline(brightness),
      enabledBorder: outline(brightness),
      focusedBorder: outline(brightness, color: focusColor, width: 1.5),
      disabledBorder: outline(
        brightness,
        color: enabled.withValues(alpha: 0.45),
      ),
      errorBorder: outline(brightness, color: errorColor),
      focusedErrorBorder: outline(brightness, color: errorColor, width: 1.5),
    );
  }

  static InputDecoration inputDecoration(
    BuildContext context, {
    String? labelText,
    String? hintText,
    String? helperText,
    String? prefixText,
    String? suffixText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    String? errorText,
  }) => InputDecoration(
    labelText: labelText,
    hintText: hintText,
    helperText: helperText,
    prefixText: prefixText,
    suffixText: suffixText,
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    errorText: errorText,
  ).applyDefaults(Theme.of(context).inputDecorationTheme);

  static BoxDecoration fieldBox(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return BoxDecoration(
      color: fillColor(brightness),
      borderRadius: borderRadius,
      border: Border.all(color: borderColor(brightness), width: 1),
    );
  }
}
