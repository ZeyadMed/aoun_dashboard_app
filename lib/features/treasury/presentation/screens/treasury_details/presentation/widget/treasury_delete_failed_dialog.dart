import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';

/// الحذف اترفض ("لا يمكن حذف خزنة عليها حركات أو سندات، يمكنك إيقافها
/// بدلاً من ذلك."): رسالة السيرفر وزرار "إيقاف الخزنة".
abstract final class TreasuryDeleteFailedDialog {
  const TreasuryDeleteFailedDialog._();

  /// `true` لو المستخدم اختار "إيقاف الخزنة".
  static Future<bool> show(
    BuildContext context, {
    required String message,
  }) async {
    final deactivate = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        icon: Icon(Icons.info_outline, size: 36.sp, color: AppColors.error),
        title: Text(
          'treasuries.delete_failed_title'.tr(),
          textAlign: TextAlign.center,
          style: AppTextTheme.h4,
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTextTheme.body2,
              ),
              SizedBox(height: 12.h),
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: AppColors.infoLight,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  'treasuries.deactivate_hint'.tr(),
                  textAlign: TextAlign.center,
                  style: AppTextTheme.caption.copyWith(color: AppColors.info),
                ),
              ),
            ],
          ),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actionsOverflowButtonSpacing: 8.h,
        actionsPadding: EdgeInsetsDirectional.fromSTEB(16.w, 0, 16.w, 12.h),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              'common.cancel'.tr(),
              style: AppTextTheme.body2.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.warning),
            icon: Icon(Icons.pause_circle_outline, size: 18.sp),
            label: Text(
              'treasuries.deactivate'.tr(),
              style: AppTextTheme.buttonSmall,
            ),
          ),
        ],
      ),
    );
    return deactivate ?? false;
  }
}
