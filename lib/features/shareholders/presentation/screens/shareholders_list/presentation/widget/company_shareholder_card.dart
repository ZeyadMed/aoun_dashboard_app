import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/shareholder_model.dart';
import 'ownership_bar.dart';

/// صف الشركة: كارت مميز بأيقونة مبنى، والضغط عليه بيفتح كشف أرباح
/// الشركة. رصيدها معلوماتي بس (مفيهوش فلوس حقيقية).
class CompanyShareholderCard extends StatelessWidget {
  const CompanyShareholderCard({super.key, required this.company});

  final Shareholder company;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14.r);
    final negative = company.contributedAmount < 0;

    return Material(
      color: AppColors.mainLight,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: () => context.push(AppRouter.companyProfitStatement),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: AppColors.mainAppColor.withValues(alpha: 0.35),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8.r),
                    decoration: BoxDecoration(
                      color: AppColors.mainAppColor,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Icon(
                      Icons.apartment_rounded,
                      size: 22.sp,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          company.name.isEmpty
                              ? 'shareholders.company'.tr()
                              : company.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextTheme.body1.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.mainAppColor,
                          ),
                        ),
                        Text(
                          'shareholders.company_card_sub'.tr(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.chevron_left_rounded,
                    size: 22.sp,
                    color: AppColors.mainAppColor,
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              OwnershipBar(
                label: 'shareholders.company_balance'.tr(),
                amount: company.contributedAmount,
                percentage: company.ownedPercentage,
                color: negative ? AppColors.error : AppColors.mainAppColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
