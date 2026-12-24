import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';

/// اختيار المستخدم في ديالوج الحذف.
enum DeleteRepresentativeChoice { delete, deactivate }

/// تأكيد أحمر: "حذف المندوب سيحذف حساب دخوله أيضاً. لا يمكن التراجع."،
/// ومعاه اقتراح "تغيير الحالة لغير نشط" بدل الحذف.
///
/// [message] بيستبدل الرسالة الافتراضية (رسالة السيرفر لما الحذف يفشل).
abstract final class DeleteRepresentativeDialog {
  const DeleteRepresentativeDialog._();

  /// بترجع `null` لو المستخدم لغى.
  static Future<DeleteRepresentativeChoice?> show(
    BuildContext context, {
    required String name,
    String? message,
    bool allowDelete = true,
  }) =>
      showDialog<DeleteRepresentativeChoice>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          icon: Icon(
            allowDelete ? Icons.delete_forever_outlined : Icons.info_outline,
            size: 36.sp,
            color: AppColors.error,
          ),
          title: Text(
            allowDelete
                ? 'representatives.delete_title'.tr(namedArgs: {'name': name})
                : 'representatives.delete_failed_title'.tr(),
            textAlign: TextAlign.center,
            style: AppTextTheme.h4,
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  message ?? 'representatives.delete_body'.tr(),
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
                    'representatives.deactivate_hint'.tr(),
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
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                'common.cancel'.tr(),
                style: AppTextTheme.body2.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            OutlinedButton(
              onPressed: () => Navigator.of(dialogContext)
                  .pop(DeleteRepresentativeChoice.deactivate),
              child: Text(
                'representatives.deactivate_instead'.tr(),
                style: AppTextTheme.buttonSmall.copyWith(color: AppColors.info),
              ),
            ),
            if (allowDelete)
              FilledButton(
                onPressed: () => Navigator.of(dialogContext)
                    .pop(DeleteRepresentativeChoice.delete),
                style: FilledButton.styleFrom(backgroundColor: AppColors.error),
                child: Text(
                  'common.delete'.tr(),
                  style: AppTextTheme.buttonSmall,
                ),
              ),
          ],
        ),
      );
}
