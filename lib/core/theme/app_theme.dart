import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'app_colors.dart';
import 'app_text_theme.dart';

abstract interface class AppTheme {
  static ThemeData get light => ThemeData(
    brightness: Brightness.light,
    useMaterial3: true,
    primaryColor: AppColors.mainAppColor,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.mainAppColor,
      primary: AppColors.mainAppColor,
      secondary: AppColors.secondaryColor,
      surface: AppColors.bgSecondary,
      error: AppColors.error,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: AppColors.textPrimary,
      onError: Colors.white,
    ),
    scaffoldBackgroundColor: AppColors.bgPrimary,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.mainAppColor,
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
      titleTextStyle: AppTextTheme.h3.copyWith(color: Colors.white),
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
    ),
    fontFamily: 'Alexandria',
    textTheme: TextTheme(
      bodyLarge: AppTextTheme.bodyLarge,
      bodyMedium: AppTextTheme.bodyMedium,
      bodySmall: AppTextTheme.bodySmall,
      labelLarge: AppTextTheme.labelLarge,
      labelMedium: AppTextTheme.labelMedium,
      labelSmall: AppTextTheme.labelSmall,
      titleLarge: AppTextTheme.titleLarge,
      titleMedium: AppTextTheme.titleMedium,
      titleSmall: AppTextTheme.titleSmall,
      displayLarge: AppTextTheme.displayLarge,
      displayMedium: AppTextTheme.displayMedium,
      displaySmall: AppTextTheme.displaySmall,
      headlineLarge: AppTextTheme.headlineLarge,
      headlineMedium: AppTextTheme.headlineMedium,
      headlineSmall: AppTextTheme.headlineSmall,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.mainAppColor,
        foregroundColor: Colors.white,
        minimumSize: Size(double.infinity, 50.h),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
        ),
        textStyle: AppTextTheme.button,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.mainAppColor,
        side: const BorderSide(color: AppColors.mainAppColor),
        minimumSize: Size(double.infinity, 50.h),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
        ),
        textStyle: AppTextTheme.button.copyWith(color: AppColors.mainAppColor),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.mainAppColor,
        textStyle: AppTextTheme.labelMedium.copyWith(
          color: AppColors.mainAppColor,
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.bgSecondary,
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      hintStyle: AppTextTheme.bodySmall.copyWith(color: AppColors.textHint),
      errorStyle: AppTextTheme.caption.copyWith(color: AppColors.error),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: AppColors.border, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: AppColors.border, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: AppColors.mainAppColor, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: AppColors.error, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: AppColors.error, width: 2),
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.bgSecondary,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: const BorderSide(color: AppColors.border, width: 1),
      ),
      margin: EdgeInsets.zero,
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.border,
      space: 1,
      thickness: 1,
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: AppColors.bgSecondary,
      selectedItemColor: AppColors.mainAppColor,
      unselectedItemColor: AppColors.textHint,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
      selectedLabelStyle: AppTextTheme.caption.copyWith(
        fontWeight: FontWeight.w700,
      ),
      unselectedLabelStyle: AppTextTheme.caption,
    ),
    iconTheme: const IconThemeData(color: AppColors.textPrimary),
  );

  static ThemeData get dark => ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    primaryColor: AppColors.mainAppColor,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.mainAppColor,
      secondary: AppColors.secondaryColor,
      surface: Color(0xFF1E1E1E),
      error: AppColors.error,
    ),
    scaffoldBackgroundColor: const Color(0xFF121212),
    appBarTheme: AppBarTheme(
      backgroundColor: const Color(0xFF1E1E1E),
      systemOverlayStyle: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
      titleTextStyle: AppTextTheme.h3.copyWith(color: Colors.white),
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    fontFamily: 'Alexandria',
    iconTheme: const IconThemeData(color: Colors.white),
  );

  static CupertinoThemeData get cupertinoLight => const CupertinoThemeData(
    brightness: Brightness.light,
    primaryColor: AppColors.mainAppColor,
    scaffoldBackgroundColor: AppColors.bgPrimary,
    barBackgroundColor: Colors.white,
  );

  static CupertinoThemeData get cupertinoDark => const CupertinoThemeData(
    brightness: Brightness.dark,
    primaryColor: AppColors.mainAppColor,
    scaffoldBackgroundColor: Color(0xFF121212),
    barBackgroundColor: Color(0xFF1E1E1E),
  );
}
