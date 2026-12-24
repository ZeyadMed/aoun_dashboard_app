import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/helpers/helpers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';

/// "المستحق: 27,000 ج.م" فوق فورم الدفعة.
class PaymentOutstandingBanner extends StatelessWidget {
  const PaymentOutstandingBanner({super.key, required this.amount});

  final num amount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.errorLight,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        children: [
          Icon(Icons.savings_outlined, size: 18.sp, color: AppColors.error),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              'suppliers.outstanding_label'.tr(
                namedArgs: {'amount': AppFormat.money(amount)},
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.body2.copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
