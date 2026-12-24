import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';

/// صندوق ملخص بخلفية خفيفة: سطور "عنوان ... قيمة" (الملخص المالي،
/// التكلفة والربح).
class ContractSummaryBox extends StatelessWidget {
  const ContractSummaryBox({
    super.key,
    required this.children,
    this.title,
    this.icon,
  });

  /// نص مترجم جاهز.
  final String? title;
  final IconData? icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.mainLight,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8.h,
        children: [
          if (title != null)
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18.sp, color: AppColors.mainAppColor),
                  SizedBox(width: 6.w),
                ],
                Expanded(
                  child: Text(
                    title!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.body2.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.mainAppColor,
                    ),
                  ),
                ),
              ],
            ),
          ...children,
        ],
      ),
    );
  }
}

/// سطر في [ContractSummaryBox].
class ContractSummaryRow extends StatelessWidget {
  const ContractSummaryRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
    this.emphasized = false,
  });

  /// نصوص مترجمة/متنسّقة جاهزة.
  final String label;
  final String value;
  final Color? valueColor;

  /// للإجمالي: خط أكبر وأتقل.
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final style = emphasized ? AppTextTheme.body1 : AppTextTheme.caption;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: style.copyWith(
              color: AppColors.textSecondary,
              fontWeight: emphasized ? FontWeight.bold : null,
            ),
          ),
        ),
        SizedBox(width: 8.w),
        Flexible(
          child: Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.end,
            style: style.copyWith(
              color: valueColor ?? AppColors.textPrimary,
              fontWeight: emphasized ? FontWeight.bold : FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
