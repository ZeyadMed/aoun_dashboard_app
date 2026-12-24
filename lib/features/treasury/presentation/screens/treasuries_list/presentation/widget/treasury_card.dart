import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/treasury_model.dart';
import '../../../../shared/treasury_widgets.dart';

/// كارت الخزنة: الاسم، واسم المندوب تحته لو موجود، و👥 لو مشتركة، و Chip
/// النوع، والرصيد بخط كبير (أخضر/أحمر). الموقوفة باهتة وعليها "متوقفة".
class TreasuryCard extends StatelessWidget {
  const TreasuryCard({super.key, required this.treasury, required this.onTap});

  final Treasury treasury;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = treasury;
    final representative = t.representativeName;

    return Opacity(
      opacity: t.isActive ? 1 : 0.6,
      child: Material(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(14.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14.r),
          child: Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextTheme.body1Bold,
                          ),
                          if (representative != null &&
                              representative.isNotEmpty) ...[
                            SizedBox(height: 4.h),
                            TreasuryInfoLine(
                              icon: Icons.badge_outlined,
                              text: representative,
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (t.sharedWithAllRepresentatives) ...[
                      SizedBox(width: 8.w),
                      Tooltip(
                        message: 'treasury_common.shared'.tr(),
                        child: Icon(
                          Icons.groups_outlined,
                          size: 20.sp,
                          color: AppColors.info,
                        ),
                      ),
                    ],
                  ],
                ),
                SizedBox(height: 10.h),
                Row(
                  children: [
                    Flexible(
                      child: Wrap(
                        spacing: 6.w,
                        runSpacing: 6.h,
                        children: [
                          TreasuryTypeChip(type: t.type),
                          if (!t.isActive) const TreasuryInactiveChip(),
                        ],
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: SignedMoneyText(
                        t.currentBalance,
                        style: AppTextTheme.h3,
                        alignment: AlignmentDirectional.centerEnd,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
