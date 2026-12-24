import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';

/// شريط ملاحظة ملوّن بأيقونة (تحذير، توضيح، نجاح).
class NoticeBanner extends StatelessWidget {
  const NoticeBanner({
    super.key,
    required this.text,
    this.icon = Icons.info_outline_rounded,
    this.color = AppColors.info,
    this.background = AppColors.infoLight,
    this.bold = false,
  });

  /// نص مترجم جاهز.
  final String text;
  final IconData icon;
  final Color color;
  final Color background;
  final bool bold;

  const NoticeBanner.warning({super.key, required this.text, this.bold = false})
    : icon = Icons.warning_amber_rounded,
      color = AppColors.warning,
      background = AppColors.warningLight;

  const NoticeBanner.success({super.key, required this.text, this.bold = true})
    : icon = Icons.check_circle_outline_rounded,
      color = AppColors.success,
      background = AppColors.successLight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18.sp, color: color),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              text,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.caption.copyWith(
                color: color,
                fontWeight: bold ? FontWeight.bold : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
