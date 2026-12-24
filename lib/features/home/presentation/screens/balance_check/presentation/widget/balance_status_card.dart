import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../data/balance_check_model_request.dart';

/// كارت الحالة: أخضر لو متوازن، وأحمر بالفرق لو لأ.
class BalanceStatusCard extends StatelessWidget {
  const BalanceStatusCard({super.key, required this.data});

  final BalanceCheck data;

  @override
  Widget build(BuildContext context) {
    final ok = data.isBalanced;
    final color = ok ? AppColors.success : AppColors.error;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: ok ? AppColors.successLight : AppColors.errorLight,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(
            ok ? Icons.verified_outlined : Icons.error_outline,
            size: 36.sp,
            color: color,
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ok
                      ? 'home.balance.balanced'.tr()
                      : 'home.balance.unbalanced'.tr(
                          namedArgs: {
                            'amount': AppFormat.money(data.difference),
                          },
                        ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.h4.copyWith(color: color),
                ),
                if (!ok) ...[
                  SizedBox(height: 4.h),
                  Text(
                    'home.balance.unbalanced_sub'.tr(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.caption,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
