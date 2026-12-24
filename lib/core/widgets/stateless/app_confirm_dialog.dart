part of '../widgets.dart';

/// ديالوج تأكيد: عنوان ورسالة وزرارين (إلغاء / تأكيد).
///
/// كل النصوص مترجمة جاهزة. بترجع `true` لو المستخدم أكّد، و`false` لو
/// لغى أو قفل الديالوج.
abstract final class AppConfirmDialog {
  const AppConfirmDialog._();

  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
    required String confirmLabel,
    Color color = AppColors.error,
    String? cancelLabel,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(title, style: AppTextTheme.h4),
        content: SingleChildScrollView(
          child: Text(message, style: AppTextTheme.body2),
        ),
        actionsPadding: EdgeInsetsDirectional.fromSTEB(16.w, 0, 16.w, 12.h),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              cancelLabel ?? 'common.cancel'.tr(),
              style: AppTextTheme.body2.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(backgroundColor: color),
            child: Text(confirmLabel, style: AppTextTheme.buttonSmall),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }
}
