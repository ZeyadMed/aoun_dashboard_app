import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/helpers/helpers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../models/representative_model.dart';
import 'representative_badges.dart';

/// كارت خزنة المندوب وعمولته: الرصيد الحقيقي بخط كبير (أحمر لو سالب)،
/// وشريط المصروف من الإجمالي، والأرقام التلاتة، وزرار "صرف عمولة".
///
/// للمندوب نفس الكارت في الرئيسية باسم "خزنتي وعمولتي" من غير زرار الصرف.
class RepresentativeTreasuryCard extends StatelessWidget {
  const RepresentativeTreasuryCard({
    super.key,
    required this.treasury,
    this.title,
    this.onPay,
    this.onTap,
  });

  final RepresentativeTreasury treasury;

  /// عنوان مخصص ("خزنتي وعمولتي")، والافتراضي اسم المندوب.
  final String? title;

  /// لو `null` زرار الصرف مش بيظهر. بيظهر بس لو فيه مستحق.
  final VoidCallback? onPay;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = treasury;

    return Material(
      color: AppColors.bgSecondary,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          padding: EdgeInsets.all(14.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 18.sp,
                    color: AppColors.mainAppColor,
                  ),
                  SizedBox(width: 6.w),
                  Expanded(
                    child: Text(
                      title ?? t.representativeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.h4,
                    ),
                  ),
                  if (t.lastActivityDate != null)
                    Text(
                      AppFormat.date(t.lastActivityDate),
                      style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                    ),
                ],
              ),
              SizedBox(height: 12.h),
              Text(
                'representatives.real_balance'.tr(),
                style: AppTextTheme.caption,
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  AppFormat.money(t.balance),
                  maxLines: 1,
                  style: AppTextTheme.h2.copyWith(color: signedColor(t.balance)),
                ),
              ),
              SizedBox(height: 12.h),
              CommissionProgress(
                total: t.accumulatedCommission,
                paid: t.paidCommission,
                outstanding: t.outstandingCommission,
                ratio: t.paidRatio,
              ),
              if (onPay != null && t.hasOutstanding) ...[
                SizedBox(height: 12.h),
                OutlinedButton.icon(
                  onPressed: onPay,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.mainAppColor,
                    side: const BorderSide(color: AppColors.mainAppColor),
                    minimumSize: Size(double.infinity, 42.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                  icon: Icon(Icons.payments_outlined, size: 18.sp),
                  label: Text(
                    'representatives.pay_commission'.tr(),
                    style: AppTextTheme.body2.copyWith(
                      color: AppColors.mainAppColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// شريط نسبة المصروف من الإجمالي، وتحته الإجمالي والمصروف والمستحق.
class CommissionProgress extends StatelessWidget {
  const CommissionProgress({
    super.key,
    required this.total,
    required this.paid,
    required this.outstanding,
    required this.ratio,
  });

  final num total;
  final num paid;
  final num outstanding;

  /// 0..1.
  final double ratio;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4.r),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 8.h,
            backgroundColor: AppColors.bgTertiary,
            valueColor: const AlwaysStoppedAnimation(AppColors.success),
          ),
        ),
        SizedBox(height: 10.h),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _Amount(
                label: 'representatives.commission_total'.tr(),
                value: total,
                color: signedColor(total),
              ),
            ),
            Expanded(
              child: _Amount(
                label: 'representatives.commission_paid'.tr(),
                value: paid,
                color: AppColors.success,
              ),
            ),
            Expanded(
              child: _Amount(
                label: 'representatives.commission_outstanding'.tr(),
                value: outstanding,
                color: AppColors.mainAppColor,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Amount extends StatelessWidget {
  const _Amount({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final num value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
        ),
        SizedBox(height: 2.h),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            AppFormat.money(value),
            maxLines: 1,
            style: AppTextTheme.body2.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
