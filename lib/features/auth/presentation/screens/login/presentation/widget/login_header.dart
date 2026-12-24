import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';

/// رأس شاشة الدخول: اللوجو واسم التطبيق على خلفية متدرّجة.
class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        22.w,
        MediaQuery.of(context).padding.top + 28.h,
        22.w,
        28.h,
      ),
      decoration: const BoxDecoration(gradient: AppColors.mainGradient),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          PositionedDirectional(
            top: -40.h,
            start: -40.w,
            child: Container(
              width: 140.r,
              height: 140.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.whiteColor.withValues(alpha: 0.07),
                  width: 30.r,
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 72.r,
                height: 72.r,
                padding: EdgeInsets.all(8.r),
                decoration: BoxDecoration(
                  color: AppColors.whiteColor,
                  borderRadius: BorderRadius.circular(18.r),
                ),
                child: Image.asset(
                  'assets/svg/logo_app.png',
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(height: 14.h),
              Text(
                'auth.title'.tr(),
                style: AppTextTheme.h1.copyWith(color: AppColors.whiteColor),
              ),
              SizedBox(height: 4.h),
              Text(
                'auth.subtitle'.tr(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.bodySmall.copyWith(
                  color: AppColors.whiteColor.withValues(alpha: 0.75),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
