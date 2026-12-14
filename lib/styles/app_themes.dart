import 'package:material_ui/material_ui.dart';
import 'package:pecunia/styles/app_border_style.dart';
import 'package:pecunia/styles/app_colors.dart';
import 'package:pecunia/styles/app_system_ui.dart';
import 'package:pecunia/styles/app_text_style.dart';

class AppThemes {
  AppThemes._();

  static ThemeData get theme => ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: AppColors.lightBackground,
    appBarTheme: AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: AppColors.lightBackground,
      foregroundColor: const Color(0xFF0F172A),
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: AppSystemUi.overlayFor(Brightness.light),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.lightSheetBackground,
      surfaceTintColor: Colors.transparent,
    ),
    elevatedButtonTheme: _elevatedButtonTheme,
    primarySwatch: AppColors.primary,
    primaryColor: AppColors.brandGreenLight,
    colorScheme: const ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.brandGreenLight,
      onPrimary: Colors.white,
      secondary: AppColors.brandGreenLight,
      onSecondary: Colors.white,
      error: AppColors.error,
      onError: Colors.white,
      surface: AppColors.lightSurface,
      onSurface: Color(0xFF0F172A),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: AppColors.lightSurface,
      surfaceTintColor: Colors.transparent,
    ),
    inputDecorationTheme: AppBorderStyle.decorationTheme(Brightness.light),
  );

  static ThemeData get darkTheme => ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.darkBackground,
    appBarTheme: AppBarTheme(
      elevation: 0,
      scrolledUnderElevation: 0,
      backgroundColor: AppColors.darkBackground,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: AppSystemUi.overlayFor(Brightness.dark),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.darkSheetBackground,
      surfaceTintColor: Colors.transparent,
    ),
    elevatedButtonTheme: _elevatedButtonDarkTheme,
    primarySwatch: AppColors.primary,
    primaryColor: AppColors.brandGreenDark,
    colorScheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.brandGreenDark,
      onPrimary: Colors.black,
      secondary: AppColors.brandGreenDark,
      onSecondary: Colors.black,
      error: AppColors.expenseBrightDark,
      onError: Colors.black,
      surface: AppColors.darkSurface,
      onSurface: Colors.white,
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: AppColors.darkSurfaceElevated,
      surfaceTintColor: Colors.transparent,
    ),
    inputDecorationTheme: AppBorderStyle.decorationTheme(Brightness.dark),
  );

  // --------------------------------------------------------------------------------------------

  static ElevatedButtonThemeData get _elevatedButtonTheme =>
      ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brandGreenLight,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.black.withValues(alpha: 0.08),
          disabledForegroundColor: Colors.black38,
          elevation: 0,
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          textStyle: AppTextStyle.text16w600(),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );

  static ElevatedButtonThemeData get _elevatedButtonDarkTheme =>
      ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brandGreenDark,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.white.withValues(alpha: 0.08),
          disabledForegroundColor: Colors.white38,
          elevation: 0,
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          textStyle: AppTextStyle.text16w600(),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
}
