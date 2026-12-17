import 'package:material_ui/material_ui.dart';

/// Design tokens for Pecunia — Warm Terracotta (Crisp Bento).
class AppColors {
  AppColors._();

  // Semantic financial colors (Light canonical)
  static const Color income = Color(0xFF006A63);
  static const Color onIncome = Color(0xFFFFFFFF);
  static const Color incomeContainer = Color(0xFFD8F5F1);
  static const Color onIncomeContainer = Color(0xFF003733);

  static const Color expense = Color(0xFFC2410C);
  static const Color onExpense = Color(0xFFFFFFFF);
  static const Color expenseContainer = Color(0xFFFFEDE8);
  static const Color onExpenseContainer = Color(0xFF5D1800);

  static const Color warning = Color(0xFFB45309);
  static const Color onWarning = Color(0xFFFFFFFF);

  // Semantic financial colors (Dark)
  static const Color incomeDark = Color(0xFF80D5CB);
  static const Color onIncomeDark = Color(0xFF003733);
  static const Color incomeContainerDark = Color(0xFF004F49);
  static const Color onIncomeContainerDark = Color(0xFF9AF0E5);

  static const Color expenseDark = Color(0xFFFFB59D);
  static const Color onExpenseDark = Color(0xFF5D1800);
  static const Color expenseContainerDark = Color(0xFF5D1800);
  static const Color onExpenseContainerDark = Color(0xFFFFECE7);

  static const Color warningDark = Color(0xFFF59E0B);

  // Light Palette
  static const Color lightPrimary = Color(0xFF9B2F00);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightPrimaryContainer = Color(0xFFC2410C);
  static const Color lightOnPrimaryContainer = Color(0xFFFFECE7);
  static const Color lightSecondary = Color(0xFF006A63);
  static const Color lightOnSecondary = Color(0xFFFFFFFF);
  static const Color lightSecondaryContainer = Color(0xFF99EFE5);
  static const Color lightOnSecondaryContainer = Color(0xFF004F49);
  static const Color lightTertiary = Color(0xFF0051AF);
  static const Color lightOnTertiary = Color(0xFFFFFFFF);
  static const Color lightTertiaryContainer = Color(0xFF0069DE);
  static const Color lightOnTertiaryContainer = Color(0xFFECF0FF);
  static const Color lightError = Color(0xFFBA1A1A);
  static const Color lightOnError = Color(0xFFFFFFFF);
  static const Color lightErrorContainer = Color(0xFFFFDAD6);
  static const Color lightOnErrorContainer = Color(0xFF93000A);
  static const Color lightBackground = Color(0xFFFCF9F6);
  static const Color lightOnBackground = Color(0xFF1B1C1A);
  static const Color lightSurface = Color(0xFFFCF9F6);
  static const Color lightSurfaceDim = Color(0xFFDCDAD7);
  static const Color lightSurfaceBright = Color(0xFFFCF9F6);
  static const Color lightSurfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color lightSurfaceContainerLow = Color(0xFFF6F3F0);
  static const Color lightSurfaceContainer = Color(0xFFF0EDEA);
  static const Color lightSurfaceContainerHigh = Color(0xFFEAE8E5);
  static const Color lightSurfaceContainerHighest = Color(0xFFE5E2DF);
  static const Color lightOnSurface = Color(0xFF1B1C1A);
  static const Color lightSurfaceVariant = Color(0xFFFFDBD0);
  static const Color lightOnSurfaceVariant = Color(0xFF59413A);
  static const Color lightOutline = Color(0xFF8D7168);
  static const Color lightOutlineVariant = Color(0xFFE6DDD8);
  static const Color lightInverseSurface = Color(0xFF31302F);
  static const Color lightInverseOnSurface = Color(0xFFF3F0ED);
  static const Color lightInversePrimary = Color(0xFFFFB59D);

  // Dark Palette
  static const Color darkPrimary = Color(0xFFFFB59D);
  static const Color darkOnPrimary = Color(0xFF5D1800);
  static const Color darkPrimaryContainer = Color(0xFFC2410C);
  static const Color darkOnPrimaryContainer = Color(0xFFFFECE7);
  static const Color darkSecondary = Color(0xFF80D5CB);
  static const Color darkOnSecondary = Color(0xFF003733);
  static const Color darkSecondaryContainer = Color(0xFF007068);
  static const Color darkOnSecondaryContainer = Color(0xFF9AF0E5);
  static const Color darkTertiary = Color(0xFFADC6FF);
  static const Color darkOnTertiary = Color(0xFF002E69);
  static const Color darkTertiaryContainer = Color(0xFF0069DE);
  static const Color darkOnTertiaryContainer = Color(0xFFECF0FF);
  static const Color darkError = Color(0xFFFFB4AB);
  static const Color darkOnError = Color(0xFF690005);
  static const Color darkErrorContainer = Color(0xFF93000A);
  static const Color darkOnErrorContainer = Color(0xFFFFDAD6);
  static const Color darkBackground = Color(0xFF131312);
  static const Color darkOnBackground = Color(0xFFE5E2DF);
  static const Color darkSurface = Color(0xFF131312);
  static const Color darkSurfaceDim = Color(0xFF131312);
  static const Color darkSurfaceBright = Color(0xFF393937);
  static const Color darkSurfaceContainerLowest = Color(0xFF0E0E0D);
  static const Color darkSurfaceContainerLow = Color(0xFF1B1C1A);
  static const Color darkSurfaceContainer = Color(0xFF20201E);
  static const Color darkSurfaceContainerHigh = Color(0xFF2A2A28);
  static const Color darkSurfaceContainerHighest = Color(0xFF353533);
  static const Color darkOnSurface = Color(0xFFE5E2DF);
  static const Color darkSurfaceVariant = Color(0xFF59413A);
  static const Color darkOnSurfaceVariant = Color(0xFFE1BFB5);
  static const Color darkOutline = Color(0xFFA88A81);
  static const Color darkOutlineVariant = Color(0xFF412B24);
  static const Color darkInverseSurface = Color(0xFFE5E2DF);
  static const Color darkInverseOnSurface = Color(0xFF31302F);
  static const Color darkInversePrimary = Color(0xFFAC3400);

  // Legacy aliases mapped to Warm Terracotta
  static const Color error = lightError;
  static const Color edit = lightError;
  static const Color disable = Color(0xFF8D7168);
  static const Color accentIndigo = lightPrimary;
  static const Color borderColor = lightOutlineVariant;
  static const MaterialColor primarySwatch = Colors.deepOrange;

  static bool _isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  // Design-system context accessors
  static Color primary(BuildContext context) =>
      _isDark(context) ? darkPrimary : lightPrimary;

  static Color onPrimary(BuildContext context) =>
      _isDark(context) ? darkOnPrimary : lightOnPrimary;

  static Color primaryContainer(BuildContext context) =>
      _isDark(context) ? darkPrimaryContainer : lightPrimaryContainer;

  static Color onPrimaryContainer(BuildContext context) =>
      _isDark(context) ? darkOnPrimaryContainer : lightOnPrimaryContainer;

  static Color secondary(BuildContext context) =>
      _isDark(context) ? darkSecondary : lightSecondary;

  static Color onSecondary(BuildContext context) =>
      _isDark(context) ? darkOnSecondary : lightOnSecondary;

  static Color secondaryContainer(BuildContext context) =>
      _isDark(context) ? darkSecondaryContainer : lightSecondaryContainer;

  static Color onSecondaryContainer(BuildContext context) =>
      _isDark(context) ? darkOnSecondaryContainer : lightOnSecondaryContainer;

  static Color tertiary(BuildContext context) =>
      _isDark(context) ? darkTertiary : lightTertiary;

  static Color errorContainer(BuildContext context) =>
      _isDark(context) ? darkErrorContainer : lightErrorContainer;

  static Color onErrorContainer(BuildContext context) =>
      _isDark(context) ? darkOnErrorContainer : lightOnErrorContainer;

  static Color background(BuildContext context) =>
      _isDark(context) ? darkBackground : lightBackground;

  static Color surface(BuildContext context) =>
      _isDark(context) ? darkSurface : lightSurface;

  static Color surfaceContainerLowest(BuildContext context) => _isDark(context)
      ? darkSurfaceContainerLowest
      : lightSurfaceContainerLowest;

  static Color surfaceContainerLow(BuildContext context) =>
      _isDark(context) ? darkSurfaceContainerLow : lightSurfaceContainerLow;

  static Color surfaceContainer(BuildContext context) =>
      _isDark(context) ? darkSurfaceContainer : lightSurfaceContainer;

  static Color surfaceContainerHigh(BuildContext context) =>
      _isDark(context) ? darkSurfaceContainerHigh : lightSurfaceContainerHigh;

  static Color surfaceContainerHighest(BuildContext context) => _isDark(context)
      ? darkSurfaceContainerHighest
      : lightSurfaceContainerHighest;

  static Color onSurface(BuildContext context) =>
      _isDark(context) ? darkOnSurface : lightOnSurface;

  static Color onSurfaceVariant(BuildContext context) =>
      _isDark(context) ? darkOnSurfaceVariant : lightOnSurfaceVariant;

  static Color outline(BuildContext context) =>
      _isDark(context) ? darkOutline : lightOutline;

  static Color outlineVariant(BuildContext context) =>
      _isDark(context) ? darkOutlineVariant : lightOutlineVariant;

  static Color inverseSurface(BuildContext context) =>
      _isDark(context) ? darkInverseSurface : lightInverseSurface;

  static Color inverseOnSurface(BuildContext context) =>
      _isDark(context) ? darkInverseOnSurface : lightInverseOnSurface;

  static Color inversePrimary(BuildContext context) =>
      _isDark(context) ? darkInversePrimary : lightInversePrimary;

  static Color incomeContainerColor(BuildContext context) =>
      _isDark(context) ? incomeContainerDark : incomeContainer;

  static Color onIncomeContainerColor(BuildContext context) =>
      _isDark(context) ? onIncomeContainerDark : onIncomeContainer;

  static Color expenseContainerColor(BuildContext context) =>
      _isDark(context) ? expenseContainerDark : expenseContainer;

  static Color onExpenseContainerColor(BuildContext context) =>
      _isDark(context) ? onExpenseContainerDark : onExpenseContainer;

  static Color warningColor(BuildContext context) =>
      _isDark(context) ? warningDark : warning;

  // Existing helper methods preserved & remapped to Warm Terracotta
  static Color brandAccent(BuildContext context) => primary(context);

  static Color settingsIcon(BuildContext context) => primary(context);

  static Color incomeOnSurface(BuildContext context) =>
      _isDark(context) ? incomeDark : income;

  static Color expenseOnSurface(BuildContext context) =>
      _isDark(context) ? expenseDark : expense;

  static Color expenseAccent(BuildContext context) =>
      _isDark(context) ? expenseDark : expense;

  static Color errorOnSurface(BuildContext context) =>
      _isDark(context) ? darkError : lightError;

  static Color neutralSecondary(BuildContext context) =>
      onSurfaceVariant(context);

  static Color neutralMuted(BuildContext context) => outline(context);

  static Color accentOnSurface(BuildContext context) => primary(context);

  static Color surfaceElevated(BuildContext context) =>
      surfaceContainerLow(context);

  static Color sheetBackground(BuildContext context) =>
      surfaceContainerLowest(context);

  static Color cardBorder(BuildContext context) => outlineVariant(context);

  static Color activePillFill(BuildContext context) =>
      _isDark(context) ? expenseContainerDark : expenseContainer;

  static Color backgroundContent(BuildContext context) =>
      surfaceContainerLow(context);

  static Color panel(BuildContext context) {
    final baseColor = surface(context);
    return baseColor.withValues(alpha: 0.95);
  }

  static Color overlayBase(BuildContext context) => surface(context);
}
