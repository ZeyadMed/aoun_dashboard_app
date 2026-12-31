import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/constant/app_breakpoints.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';

/// الشريط الثابت تحت (RTL من اليمين): إلغاء · السابق · التالي / حفظ.
class DirectContractNavBar extends StatelessWidget {
  const DirectContractNavBar({
    super.key,
    required this.showBack,
    required this.isLast,
    required this.isEdit,
    required this.submitting,
    required this.loading,
    required this.onCancel,
    required this.onBack,
    required this.onNext,
  });

  final bool showBack;
  final bool isLast;
  final bool isEdit;
  final bool submitting;

  /// تحميل الـ lookups — "التالي" بيتقفل.
  final bool loading;
  final VoidCallback onCancel;
  final VoidCallback onBack;
  final VoidCallback onNext;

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
                  // في المراجعة "حفظ العقد" بياخد مساحته، والإلغاء من زرار
                  // الرجوع فوق.
                  if (!isLast)
                    Expanded(
                      child: _OutlineButton(
                        label: 'direct_contract.cancel'.tr(),
                        onPressed: submitting ? null : onCancel,
                      ),
                    ),
                  if (showBack)
                    Expanded(
                      child: _OutlineButton(
                        label: 'direct_contract.back'.tr(),
                        icon: Icons.arrow_back,
                        onPressed: submitting ? null : onBack,
                      ),
                    ),
                  Expanded(
                    flex: 2,
                    child: isLast
                        ? _PrimaryButton(
                            label: submitting
                                ? 'direct_contract.saving'.tr()
                                : (isEdit
                                          ? 'direct_contract.update'
                                          : 'direct_contract.save')
                                      .tr(),
                            loading: submitting,
                            prominent: true,
                            onPressed: submitting ? null : onNext,
                          )
                        : _PrimaryButton(
                            label: 'direct_contract.next'.tr(),
                            trailingIcon: Icons.arrow_forward,
                            onPressed: loading ? null : onNext,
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

class _OutlineButton extends StatelessWidget {
  const _OutlineButton({required this.label, this.onPressed, this.icon});

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;

    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: Size(0, 46.h),
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        backgroundColor: AppColors.bgSecondary,
        side: BorderSide(color: AppColors.borderDark),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16.sp, color: AppColors.textPrimary),
            SizedBox(width: 4.w),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.caption.copyWith(
                fontSize: 13.sp,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.onPressed,
    this.trailingIcon,
    this.loading = false,
    this.prominent = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? trailingIcon;
  final bool loading;

  /// زرار الحفظ: أطول وخطه أكبر.
  final bool prominent;

  @override
  Widget build(BuildContext context) {
    final icon = trailingIcon;

    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.mainAppColor,
        disabledBackgroundColor: AppColors.mainAppColor.withValues(
          alpha: loading ? 1 : 0.5,
        ),
        minimumSize: Size(0, prominent ? 52.h : 46.h),
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (loading) ...[
            SizedBox(
              width: 16.sp,
              height: 16.sp,
              child: const CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            ),
            SizedBox(width: 8.w),
          ],
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style:
                    prominent ? AppTextTheme.button : AppTextTheme.buttonSmall,
              ),
            ),
          ),
          if (icon != null) ...[
            SizedBox(width: 4.w),
            Icon(icon, size: 16.sp, color: Colors.white),
          ],
        ],
      ),
    );
  }
}
