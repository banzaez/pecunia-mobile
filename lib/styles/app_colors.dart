import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  // Brand emerald accent (primary interactive color in the new design)
  static const Color brandGreenLight = Color(0xFF16A34A);
  static const Color brandGreenDark = Color(0xFF22C55E);
  static const Color brandGreenGlow = Color(0xFF30D158);

  // Surfaces
  static const Color darkBackground = Color(0xFF050708);
  static const Color darkSurface = Color(0xFF0E1114);
  static const Color darkSurfaceElevated = Color(0xFF14181F);
  static const Color darkSheetBackground = Color(0xFF0D1015);

  static const Color lightBackground = Color(0xFFF5F7F6);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFF0F4F2);
  static const Color lightSheetBackground = Color(0xFFFFFFFF);

  static const Color disable = Color(0xFF757575);
  static const Color error = Color(0xFFDC2626);
  static const Color edit = Color(0xFFDC2626);

  static const Color income = Color(0xFF16A34A);
  static const Color expense = Color(0xFFDC2626);

  static const Color incomeBright = Color(0xFF16A34A);
  static const Color incomeBrightDark = Color(0xFF30D158);
  static const Color expenseBright = Color(0xFFDC2626);
  static const Color expenseBrightDark = Color(0xFFFF5A5F);

  static const Color accentIndigo = Color(0xFF16A34A);
  static const Color accentIndigoDark = Color(0xFF22C55E);

  static const Color settingsIconLight = Color(0xFF4F63D2);
  static const Color settingsIconDark = Color(0xFF6E8BFF);

  static const MaterialColor primary = Colors.green;
  static const Color borderColor = Colors.grey;

  static Color brandAccent(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? brandGreenDark : brandGreenLight;
  }

  static Color settingsIcon(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? settingsIconDark : settingsIconLight;
  }

  static Color incomeOnSurface(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? incomeBrightDark : incomeBright;
  }

  static Color expenseOnSurface(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? Colors.white : const Color(0xFF111827);
  }

  static Color expenseAccent(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? expenseBrightDark : expenseBright;
  }

  static Color errorOnSurface(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? expenseBrightDark : error;
  }

  static Color neutralSecondary(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? const Color(0xFF9CA3AF) : const Color(0xFF64748B);
  }

  static Color neutralMuted(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? const Color(0xFF6B7280) : const Color(0xFF94A3B8);
  }

  static Color accentOnSurface(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? brandGreenDark : brandGreenLight;
  }

  static Color background(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? darkBackground
      : lightBackground;

  static Color surface(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? darkSurface
      : lightSurface;

  static Color surfaceElevated(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? darkSurfaceElevated
      : lightSurfaceElevated;

  static Color sheetBackground(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? darkSheetBackground
      : lightSheetBackground;

  static Color cardBorder(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? Colors.white.withValues(alpha: 0.08)
      : Colors.black.withValues(alpha: 0.07);

  static Color activePillFill(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xFF0D2818)
      : const Color(0xFFECFDF3);

  static Color backgroundContent(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? darkSurfaceElevated
      : lightSurfaceElevated;

  static Color panel(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark ? darkBackground : lightBackground;
    return baseColor.withValues(alpha: isDark ? 0.9 : 0.94);
  }

  static Color overlayBase(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? darkBackground
      : lightBackground;
}
