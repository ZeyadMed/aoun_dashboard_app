import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/constant/app_breakpoints.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';

/// إلغاء · اعتماد الفاتورة والمتابعة / تحديث الفاتورة.
class DirectInvoiceBottomBar extends StatelessWidget {
  const DirectInvoiceBottomBar({
    super.key,
    required this.isEditDraft,
    required this.onCancel,
    required this.onConfirm,
  });

  final bool isEditDraft;
  final VoidCallback onCancel;

  /// `null` = مقفول (الفورم ناقص أو المدفوع أكبر من الإجمالي).
  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: context.isTablet
                    ? AppBreakpoints.maxContentWidth
                    : double.infinity,
              ),
              child: Row(
                spacing: 8.w,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onCancel,
                      style: OutlinedButton.styleFrom(
                        minimumSize: Size(0, 46.h),
                        backgroundColor: AppColors.bgSecondary,
                        side: BorderSide(color: AppColors.borderDark),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      child: Text(
                        'direct_contract.cancel'.tr(),
                        style: AppTextTheme.caption.copyWith(
                          fontSize: 13.sp,
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: onConfirm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.mainAppColor,
                        disabledBackgroundColor: AppColors.mainAppColor
                            .withValues(alpha: 0.5),
                        minimumSize: Size(0, 46.h),
                        padding: EdgeInsets.symmetric(horizontal: 10.w),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      child: Text(
                        (isEditDraft
                                ? 'direct_invoice.update'
                                : 'direct_invoice.confirm')
                            .tr(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextTheme.buttonSmall,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
