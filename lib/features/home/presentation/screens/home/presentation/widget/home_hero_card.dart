import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/home_summary_model.dart';

/// الكارت الكبير أول الشاشة: المحصّل هذا الشهر ونسبة النمو، ودائرة نسبة
/// التحصيل.
class HomeHeroCard extends StatelessWidget {
  const HomeHeroCard({super.key, required this.summary});

  final HomeSummary summary;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        gradient: AppColors.mainGradient,
        borderRadius: BorderRadius.circular(18.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'home.kpi.collected_this_month'.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.body2.copyWith(
                    color: AppColors.whiteColor.withValues(alpha: 0.85),
                  ),
                ),
                SizedBox(height: 6.h),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    AppFormat.money(summary.collectedThisMonth),
                    style: AppTextTheme.h1.copyWith(
                      color: AppColors.whiteColor,
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                _GrowthChip(percent: summary.collectedGrowthPercent),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          _CollectionRate(summary: summary),
        ],
      ),
    );
  }
}

/// النمو عن الشهر اللي فات: سهم أخضر لفوق أو أحمر لتحت.
class _GrowthChip extends StatelessWidget {
  const _GrowthChip({required this.percent});

  final double percent;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = percent > 0
        ? (Icons.arrow_upward, AppColors.success)
        : percent < 0
            ? (Icons.arrow_downward, AppColors.error)
            : (Icons.remove, AppColors.greyColor); // جوه pill أبيض في الوضعين

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14.sp, color: color),
          SizedBox(width: 4.w),
          Flexible(
            child: Text(
              'home.kpi.growth'.tr(
                namedArgs: {'percent': AppFormat.percent(percent.abs())},
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.caption.copyWith(
                color: color,
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// دائرة نسبة التحصيل. الدائرة بتقف عند 100%، والنص بيعرض النسبة الحقيقية
/// (ممكن تعدّي 100%). أخضر لو وصلنا للهدف، وأحمر لو أقل.
class _CollectionRate extends StatelessWidget {
  const _CollectionRate({required this.summary});

  final HomeSummary summary;

  @override
  Widget build(BuildContext context) {
    final color =
        summary.reachedCollectionTarget ? AppColors.success : AppColors.error;
    final size = 84.r;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          padding: EdgeInsets.all(6.r),
          decoration: const BoxDecoration(
            color: AppColors.whiteColor,
            shape: BoxShape.circle,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: (summary.collectionRatePercent / 100).clamp(0.0, 1.0),
                strokeWidth: 6.r,
                backgroundColor: AppColors.bgTertiary,
                valueColor: AlwaysStoppedAnimation(color),
              ),
              Center(
                child: Padding(
                  padding: EdgeInsets.all(8.r),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      AppFormat.percent(summary.collectionRatePercent),
                      style: AppTextTheme.h4.copyWith(color: color),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          'home.kpi.collection_rate'.tr(),
          maxLines: 1,
          style: AppTextTheme.caption.copyWith(
            color: AppColors.whiteColor,
            fontSize: 11.sp,
          ),
        ),
        Text(
          'home.kpi.collection_target'.tr(
            namedArgs: {
              'percent': AppFormat.percent(summary.collectionTargetPercent),
            },
          ),
          maxLines: 1,
          style: AppTextTheme.caption.copyWith(
            color: AppColors.whiteColor.withValues(alpha: 0.75),
            fontSize: 10.sp,
          ),
        ),
      ],
    );
  }
}
