import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/helpers/helpers.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';

/// عنوان اليوم اللي بيثبت فوق حركاته وهي بتتسكرول: "اليوم" / "أمس" / التاريخ.
class OperationDayHeader extends StatelessWidget {
  const OperationDayHeader({super.key, required this.day});

  /// اليوم بالتوقيت المحلي (من غير وقت)، و`null` لو الحركة من غير تاريخ.
  final DateTime? day;

  static String labelOf(DateTime? day) {
    if (day == null) return '-';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'treasury_common.today'.tr();
    if (diff == 1) return 'treasury_common.yesterday'.tr();
    return AppFormat.date(day);
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      // خلفية الشاشة نفسها عشان الحركات متبانش وراه وهو مثبّت.
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Padding(
        padding: EdgeInsetsDirectional.only(top: 10.h, bottom: 8.h),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 14.sp,
              color: AppColors.mainAppColor,
            ),
            SizedBox(width: 6.w),
            Expanded(
              child: Text(
                labelOf(day),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.captionBold.copyWith(
                  color: AppColors.mainAppColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
