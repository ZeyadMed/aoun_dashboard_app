part of '../widgets.dart';

/// رسايل الـ SnackBar الموحّدة في التطبيق.
///
/// الـ listeners بتنادي الدوال دي بدل ما كل واحدة تبني SnackBar بنفسها.
abstract final class AppSnack {
  const AppSnack._();

  static void success(BuildContext context, String message) =>
      _show(context, message, AppColors.success);

  static void error(BuildContext context, String message) =>
      _show(context, message, AppColors.error);

  static void warning(BuildContext context, String message) =>
      _show(context, message, AppColors.warning);

  static void info(BuildContext context, String message) =>
      _show(context, message, AppColors.info);

  static void _show(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption.copyWith(
              color: Colors.white,
              fontSize: 12.sp,
            ),
          ),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
          margin: EdgeInsets.symmetric(horizontal: 24.w, vertical: 8.h),
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
      );
  }
}
