import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';

/// قسم في الفصل المالي (الأصول / الالتزامات / رأس المال): رأس ملوّن
/// وتحته السطور.
class SeparationSection extends StatelessWidget {
  const SeparationSection({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.background,
    required this.children,
  });

  /// نص مترجم جاهز.
  final String title;
  final IconData icon;
  final Color color;
  final Color background;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: background,
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
            child: Row(
              children: [
                Icon(icon, size: 20.sp, color: color),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.body1Bold.copyWith(color: color),
                  ),
                ),
              ],
            ),
          ),
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, indent: 14.w, endIndent: 14.w),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// سطر في القسم: أيقونة، عنوان، وصف صغير اختياري، والقيمة على النهاية.
class SeparationRow extends StatelessWidget {
  const SeparationRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.hint,
    this.hintColor,
    this.bold = false,
  });

  final IconData icon;

  /// نصوص مترجمة جاهزة.
  final String label;
  final String? hint;
  final Color? hintColor;

  /// القيمة جاهزة (مبلغ ملوّن، أو رقم).
  final Widget value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 11.h),
      child: Row(
        children: [
          Icon(icon, size: 18.sp, color: AppColors.textHint),
          SizedBox(width: 10.w),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.body2.copyWith(
                    fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                if (hint != null) ...[
                  SizedBox(height: 2.h),
                  Text(
                    hint!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.caption.copyWith(
                      fontSize: 11.sp,
                      color: hintColor,
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(flex: 2, child: value),
        ],
      ),
    );
  }
}
