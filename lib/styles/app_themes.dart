import 'package:material_ui/material_ui.dart';
import 'package:pecunia/styles/app_border_style.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_radius.dart';
import 'package:pecunia/styles/app_system_ui.dart';
import 'package:pecunia/styles/app_text_style.dart';

class AppThemes {
  AppThemes._();

  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    fontFamily: AppTextStyle.inter,
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.lightBackground,
    appBarTheme: AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: AppColors.lightSurface,
      foregroundColor: AppColors.lightOnSurface,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: AppTextStyle.titleLg(color: AppColors.lightOnSurface),
      systemOverlayStyle: AppSystemUi.overlayFor(Brightness.light),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.lightSurfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
    ),
    elevatedButtonTheme: _elevatedButtonTheme,
    primarySwatch: AppColors.primarySwatch,
    primaryColor: AppColors.lightPrimary,
    dividerTheme: const DividerThemeData(
      color: AppColors.lightOutlineVariant,
      thickness: 1,
      space: 1,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.lightInverseSurface,
      contentTextStyle: AppTextStyle.bodyMd(
        color: AppColors.lightInverseOnSurface,
      ),
      actionTextColor: AppColors.lightInversePrimary,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
      elevation: 4,
    ),
    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.lightPrimary,
      onPrimary: AppColors.lightOnPrimary,
      primaryContainer: AppColors.lightPrimaryContainer,
      onPrimaryContainer: AppColors.lightOnPrimaryContainer,
      secondary: AppColors.lightSecondary,
      onSecondary: AppColors.lightOnSecondary,
      secondaryContainer: AppColors.lightSecondaryContainer,
      onSecondaryContainer: AppColors.lightOnSecondaryContainer,
      tertiary: AppColors.lightTertiary,
      onTertiary: AppColors.lightOnTertiary,
      tertiaryContainer: AppColors.lightTertiaryContainer,
      onTertiaryContainer: AppColors.lightOnTertiaryContainer,
      error: AppColors.lightError,
      onError: AppColors.lightOnError,
      errorContainer: AppColors.lightErrorContainer,
      onErrorContainer: AppColors.lightOnErrorContainer,
      surface: AppColors.lightSurface,
      onSurface: AppColors.lightOnSurface,
      surfaceDim: AppColors.lightSurfaceDim,
      surfaceBright: AppColors.lightSurfaceBright,
      surfaceContainerLowest: AppColors.lightSurfaceContainerLowest,
      surfaceContainerLow: AppColors.lightSurfaceContainerLow,
      surfaceContainer: AppColors.lightSurfaceContainer,
      surfaceContainerHigh: AppColors.lightSurfaceContainerHigh,
      surfaceContainerHighest: AppColors.lightSurfaceContainerHighest,
      onSurfaceVariant: AppColors.lightOnSurfaceVariant,
      outline: AppColors.lightOutline,
      outlineVariant: AppColors.lightOutlineVariant,
      inverseSurface: AppColors.lightInverseSurface,
      onInverseSurface: AppColors.lightInverseOnSurface,
      inversePrimary: AppColors.lightInversePrimary,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.lightSurfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.xlAll,
        side: const BorderSide(color: AppColors.lightOutlineVariant),
      ),
    ),
    inputDecorationTheme: AppBorderStyle.decorationTheme(Brightness.light),
    chipTheme: _chipTheme(Brightness.light),
  );

  static ThemeData get darkTheme => ThemeData(
    useMaterial3: true,
    fontFamily: AppTextStyle.inter,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.darkBackground,
    appBarTheme: AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: AppColors.darkSurface,
      foregroundColor: AppColors.darkOnSurface,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: AppTextStyle.titleLg(color: AppColors.darkOnSurface),
      systemOverlayStyle: AppSystemUi.overlayFor(Brightness.dark),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.darkSurfaceContainerLowest,
      surfaceTintColor: Colors.transparent,
    ),
    elevatedButtonTheme: _elevatedButtonDarkTheme,
    primarySwatch: AppColors.primarySwatch,
    primaryColor: AppColors.darkPrimary,
    dividerTheme: const DividerThemeData(
      color: AppColors.darkOutlineVariant,
      thickness: 1,
      space: 1,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: AppColors.darkInverseSurface,
      contentTextStyle: AppTextStyle.bodyMd(
        color: AppColors.darkInverseOnSurface,
      ),
      actionTextColor: AppColors.darkInversePrimary,
      shape: RoundedRectangleBorder(borderRadius: AppRadius.lgAll),
      elevation: 4,
    ),
    colorScheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.darkPrimary,
      onPrimary: AppColors.darkOnPrimary,
      primaryContainer: AppColors.darkPrimaryContainer,
      onPrimaryContainer: AppColors.darkOnPrimaryContainer,
      secondary: AppColors.darkSecondary,
      onSecondary: AppColors.darkOnSecondary,
      secondaryContainer: AppColors.darkSecondaryContainer,
      onSecondaryContainer: AppColors.darkOnSecondaryContainer,
      tertiary: AppColors.darkTertiary,
      onTertiary: AppColors.darkOnTertiary,
      tertiaryContainer: AppColors.darkTertiaryContainer,
      onTertiaryContainer: AppColors.darkOnTertiaryContainer,
      error: AppColors.darkError,
      onError: AppColors.darkOnError,
      errorContainer: AppColors.darkErrorContainer,
      onErrorContainer: AppColors.darkOnErrorContainer,
      surface: AppColors.darkSurface,
      onSurface: AppColors.darkOnSurface,
      surfaceDim: AppColors.darkSurfaceDim,
      surfaceBright: AppColors.darkSurfaceBright,
      surfaceContainerLowest: AppColors.darkSurfaceContainerLowest,
      surfaceContainerLow: AppColors.darkSurfaceContainerLow,
      surfaceContainer: AppColors.darkSurfaceContainer,
      surfaceContainerHigh: AppColors.darkSurfaceContainerHigh,
      surfaceContainerHighest: AppColors.darkSurfaceContainerHighest,
      onSurfaceVariant: AppColors.darkOnSurfaceVariant,
      outline: AppColors.darkOutline,
      outlineVariant: AppColors.darkOutlineVariant,
      inverseSurface: AppColors.darkInverseSurface,
      onInverseSurface: AppColors.darkInverseOnSurface,
      inversePrimary: AppColors.darkInversePrimary,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.darkSurfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.xlAll,
        side: const BorderSide(color: AppColors.darkOutlineVariant),
      ),
    ),
    inputDecorationTheme: AppBorderStyle.decorationTheme(Brightness.dark),
    chipTheme: _chipTheme(Brightness.dark),
  );

  static ChipThemeData _chipTheme(Brightness brightness) {
    final isLight = brightness == Brightness.light;
    final selectedBg = isLight
        ? AppColors.lightInverseSurface
        : AppColors.darkInverseSurface;
    final selectedFg = isLight
        ? AppColors.lightInverseOnSurface
        : AppColors.darkInverseOnSurface;
    final unselectedBg = isLight
        ? AppColors.lightSurfaceContainerLow
        : AppColors.darkSurfaceContainerLow;
    final unselectedFg = isLight
        ? AppColors.lightOnSurfaceVariant
        : AppColors.darkOnSurfaceVariant;
    final border = isLight
        ? AppColors.lightOutlineVariant
        : AppColors.darkOutlineVariant;

    return ChipThemeData(
      backgroundColor: unselectedBg,
      selectedColor: selectedBg,
      checkmarkColor: selectedFg,
      deleteIconColor: unselectedFg,
      side: BorderSide(color: border),
      shape: RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
      labelStyle: AppTextStyle.labelMd(color: unselectedFg),
      secondaryLabelStyle: AppTextStyle.labelMd(color: selectedFg),
    );
  }

  // --------------------------------------------------------------------------------------------

  static ElevatedButtonThemeData get _elevatedButtonTheme =>
      ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.lightPrimary,
          foregroundColor: AppColors.lightOnPrimary,
          disabledBackgroundColor: AppColors.lightSurfaceContainerHigh,
          disabledForegroundColor: AppColors.lightOutline,
          elevation: 0,
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          textStyle: AppTextStyle.labelLg(),
          shape: const StadiumBorder(),
        ),
      );

  static ElevatedButtonThemeData get _elevatedButtonDarkTheme =>
      ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.darkPrimaryContainer,
          foregroundColor: AppColors.darkOnPrimaryContainer,
          disabledBackgroundColor: AppColors.darkSurfaceContainerHigh,
          disabledForegroundColor: AppColors.darkOutline,
          elevation: 0,
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          textStyle: AppTextStyle.labelLg(),
          shape: const StadiumBorder(),
        ),
      );
}
