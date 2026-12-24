// `easy_localization` بتصدّر `TextDirection` بتاعة intl، وإحنا عايزين بتاعة Flutter.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';

/// الكارت الكبير فوق: صافي المركز المالي، ومعادلته تحته.
class SeparationNetPositionCard extends StatelessWidget {
  const SeparationNetPositionCard({super.key, required this.value});

  final num value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 18.h),
      decoration: BoxDecoration(
        gradient: AppColors.mainGradient,
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.account_balance_rounded,
                size: 22.sp,
                color: AppColors.whiteColor,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  'separation.net_position'.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.body1Bold.copyWith(
                    color: AppColors.whiteColor,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          // السالب بأحمر فاتح عشان يبان على الخلفية الزرقا.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              AppFormat.money(value),
              maxLines: 1,
              // عشان `-` تفضل قدام الرقم.
              textDirection: TextDirection.ltr,
              style: AppTextTheme.h1.copyWith(
                color: value < 0 ? AppColors.redLight : AppColors.whiteColor,
              ),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'separation.net_position_formula'.tr(),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption.copyWith(
              color: AppColors.whiteColor.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}
