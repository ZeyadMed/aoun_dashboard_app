import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'app_colors.dart';
import 'app_text_theme.dart';

/// الثيمين الفاتح والغامق معمولين من نفس الدالة بـ [AppPalette] مختلفة،
/// فأي تعديل في شكل عنصر بيتطبّق على الوضعين.
abstract interface class AppTheme {
  static ThemeData get light => _build(AppPalette.light, Brightness.light);

  static ThemeData get dark => _build(AppPalette.dark, Brightness.dark);

  static ThemeData _build(AppPalette p, Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;

    // AppTextTheme بيقرا لون الوضع الحالي، فهنا بنثبّت لون الثيم ده بالظبط.
    TextStyle primary(TextStyle s) => s.copyWith(color: p.textPrimary);
    TextStyle secondary(TextStyle s) => s.copyWith(color: p.textSecondary);

    final Color appBarColor = isDark ? p.bgSecondary : p.primary;

    return ThemeData(
      brightness: brightness,
      useMaterial3: true,
      primaryColor: p.primary,
      colorScheme: ColorScheme.fromSeed(
        seedColor: p.primary,
        brightness: brightness,
        primary: p.primary,
        secondary: AppColors.secondaryColor,
        surface: p.bgSecondary,
        error: AppColors.error,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: p.textPrimary,
        onSurfaceVariant: p.textSecondary,
        onError: Colors.white,
        outline: p.borderDark,
        outlineVariant: p.border,
        // الدايالوج والـ bottom sheet والقوايم بتاخد ألوانها من دول.
        surfaceContainerLowest: isDark ? p.bgPrimary : null,
        surfaceContainerLow: isDark ? p.bgSecondary : null,
        surfaceContainer: isDark ? p.bgSecondary : null,
        surfaceContainerHigh: isDark ? p.bgTertiary : null,
        surfaceContainerHighest: isDark ? p.bgTertiary : null,
      ),
      scaffoldBackgroundColor: p.bgPrimary,
      appBarTheme: AppBarTheme(
        backgroundColor: appBarColor,
        surfaceTintColor: Colors.transparent,
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        titleTextStyle: AppTextTheme.h3.copyWith(color: Colors.white),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      fontFamily: 'Alexandria',
      textTheme: TextTheme(
        bodyLarge: primary(AppTextTheme.bodyLarge),
        bodyMedium: primary(AppTextTheme.bodyMedium),
        bodySmall: primary(AppTextTheme.bodySmall),
        labelLarge: primary(AppTextTheme.labelLarge),
        labelMedium: primary(AppTextTheme.labelMedium),
        labelSmall: primary(AppTextTheme.labelSmall),
        titleLarge: primary(AppTextTheme.titleLarge),
        titleMedium: primary(AppTextTheme.titleMedium),
        titleSmall: primary(AppTextTheme.titleSmall),
        displayLarge: primary(AppTextTheme.displayLarge),
        displayMedium: primary(AppTextTheme.displayMedium),
        displaySmall: primary(AppTextTheme.displaySmall),
        headlineLarge: primary(AppTextTheme.headlineLarge),
        headlineMedium: primary(AppTextTheme.headlineMedium),
        headlineSmall: primary(AppTextTheme.headlineSmall),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.primary,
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
          foregroundColor: p.primary,
          side: BorderSide(color: p.primary),
          minimumSize: Size(double.infinity, 50.h),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r),
          ),
          textStyle: AppTextTheme.button.copyWith(color: p.primary),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.primary,
          textStyle: AppTextTheme.labelMedium.copyWith(color: p.primary),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.bgSecondary,
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        hintStyle: AppTextTheme.bodySmall.copyWith(color: p.textHint),
        labelStyle: AppTextTheme.bodySmall.copyWith(color: p.textSecondary),
        errorStyle: AppTextTheme.caption.copyWith(color: AppColors.error),
        prefixIconColor: p.textSecondary,
        suffixIconColor: p.textSecondary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: p.border, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: p.border, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: p.primary, width: 1.5),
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
        color: p.bgSecondary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
          side: BorderSide(color: p.border, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: DividerThemeData(color: p.border, space: 1, thickness: 1),
      dialogTheme: DialogThemeData(
        backgroundColor: p.bgSecondary,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: primary(AppTextTheme.h4),
        contentTextStyle: secondary(AppTextTheme.body2),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.bgSecondary,
        modalBackgroundColor: p.bgSecondary,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: p.borderDark,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: p.bgSecondary,
        surfaceTintColor: Colors.transparent,
        textStyle: primary(AppTextTheme.body2),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: p.textSecondary,
        textColor: p.textPrimary,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: p.bgSecondary,
        selectedItemColor: p.primary,
        unselectedItemColor: p.textHint,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: secondary(AppTextTheme.caption)
            .copyWith(fontWeight: FontWeight.w700),
        unselectedLabelStyle: secondary(AppTextTheme.caption),
      ),
      iconTheme: IconThemeData(color: p.textPrimary),
    );
  }

  static CupertinoThemeData get cupertinoLight => CupertinoThemeData(
    brightness: Brightness.light,
    primaryColor: AppPalette.light.primary,
    scaffoldBackgroundColor: AppPalette.light.bgPrimary,
    barBackgroundColor: AppPalette.light.bgSecondary,
  );

  static CupertinoThemeData get cupertinoDark => CupertinoThemeData(
    brightness: Brightness.dark,
    primaryColor: AppPalette.dark.primary,
    scaffoldBackgroundColor: AppPalette.dark.bgPrimary,
    barBackgroundColor: AppPalette.dark.bgSecondary,
  );
}
