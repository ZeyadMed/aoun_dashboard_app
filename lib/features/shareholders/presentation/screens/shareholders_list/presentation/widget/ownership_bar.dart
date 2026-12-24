import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';

/// رأس المال وتحته Progress بنسبة الملكية.
class OwnershipBar extends StatelessWidget {
  const OwnershipBar({
    super.key,
    required this.label,
    required this.amount,
    required this.percentage,
    this.color,
  });

  /// نص مترجم جاهز.
  final String label;
  final num amount;
  final num percentage;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? AppColors.mainAppColor;
    final ratio = (percentage / 100).clamp(0, 1).toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      AppFormat.money(amount),
                      maxLines: 1,
                      style: AppTextTheme.h4.copyWith(
                        color: amount < 0
                            ? AppColors.error
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              'shareholders.ownership'.tr(
                namedArgs: {'percent': AppFormat.percent(percentage)},
              ),
              style: AppTextTheme.caption.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        SizedBox(height: 6.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(4.r),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 6.h,
            backgroundColor: AppColors.bgTertiary,
            color: color,
          ),
        ),
      ],
    );
  }
}
