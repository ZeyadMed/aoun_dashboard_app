import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/treasury_model.dart';
import '../../../../shared/treasury_widgets.dart';

/// "إجمالي الأرصدة": مجموع أرصدة الخزن اللي في الليستة (بيتحسب هنا)،
/// أخضر لو موجب وأحمر لو سالب، وتحته عدد الخزن.
class TreasuriesTotalCard extends StatelessWidget {
  const TreasuriesTotalCard({super.key, required this.treasuries});

  final List<Treasury> treasuries;

  @override
  Widget build(BuildContext context) {
    final total = treasuries.fold<num>(0, (sum, t) => sum + t.currentBalance);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.w),
            decoration: const BoxDecoration(
              color: AppColors.mainLight,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.account_balance_wallet_outlined,
              size: 24.sp,
              color: AppColors.mainAppColor,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'treasuries.total_balances'.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.caption,
                ),
                SizedBox(height: 4.h),
                SignedMoneyText(total, style: AppTextTheme.h2),
                SizedBox(height: 2.h),
                Text(
                  'treasuries.count'.tr(
                    namedArgs: {'count': '${treasuries.length}'},
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
