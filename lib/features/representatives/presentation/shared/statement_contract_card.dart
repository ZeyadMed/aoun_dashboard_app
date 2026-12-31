import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helpers.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../models/representative_statement_model.dart';
import 'representative_badges.dart';

/// كارت عقد في كشف حساب المندوب: العميل والمنتجات والحالة، وشريط المدفوع
/// من قيمة البيع، وBadge التأخير، والعمولة "المكتسبة / الكاملة".
///
/// العقد الملغي بيظهر رمادي ومشطوب. الضغط على الكارت بيفتح العقد، وعلى
/// اسم العميل بيفتح العميل.
class StatementContractCard extends StatelessWidget {
  const StatementContractCard({
    super.key,
    required this.contract,
    this.showCommission = true,
  });

  final StatementContract contract;

  /// "الإدارة" ملهاش عمولة.
  final bool showCommission;

  @override
  Widget build(BuildContext context) {
    final c = contract;
    final cancelled = c.isCancelled;
    final strike = cancelled ? TextDecoration.lineThrough : null;

    return Opacity(
      opacity: cancelled ? 0.6 : 1,
      child: Material(
        color: cancelled ? AppColors.bgTertiary : AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(14.r),
        child: InkWell(
          onTap: () => context.push(AppRouter.contractDetailsPath(c.contractId)),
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
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: c.clientId == 0
                            ? null
                            : () => context.push(
                                  AppRouter.clientDetailsPath(c.clientId),
                                ),
                        child: Text(
                          c.clientName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextTheme.h4.copyWith(
                            decoration: strike,
                            color: AppColors.mainAppColor,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 6.w),
                    ContractStatusChip(status: c.status),
                  ],
                ),
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      size: 14.sp,
                      color: AppColors.textHint,
                    ),
                    SizedBox(width: 6.w),
                    Expanded(
                      child: Text(
                        c.productName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextTheme.caption.copyWith(decoration: strike),
                      ),
                    ),
                    Text(
                      AppFormat.date(c.dateOfSale),
                      style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                    ),
                  ],
                ),
                SizedBox(height: 10.h),
                _PaidProgress(contract: c),
                if (c.hasOverdue || showCommission) ...[
                  SizedBox(height: 10.h),
                  Wrap(
                    spacing: 6.w,
                    runSpacing: 6.h,
                    children: [
                      if (c.hasOverdue)
                        AppChip(
                          label: 'representatives.overdue_badge'.tr(
                            namedArgs: {'count': '${c.overdueInstallmentsCount}'},
                          ),
                          icon: Icons.warning_amber_rounded,
                          color: AppColors.error,
                          background: AppColors.errorLight,
                        ),
                      if (showCommission)
                        AppChip(
                          label: 'representatives.commission_earned_of'.tr(
                            namedArgs: {
                              'earned': AppFormat.number(c.commission),
                              'total':
                                  AppFormat.number(c.representativeCommission),
                            },
                          ),
                          icon: Icons.savings_outlined,
                          color: signedColor(
                            c.representativeCommission,
                            positive: AppColors.mainAppColor,
                          ),
                          background: AppColors.mainLight,
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// المدفوع من قيمة البيع، والربح (أحمر لو سالب)، والربح الباقي.
class _PaidProgress extends StatelessWidget {
  const _PaidProgress({required this.contract});

  final StatementContract contract;

  @override
  Widget build(BuildContext context) {
    final c = contract;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'representatives.paid_of_sale'.tr(
                  namedArgs: {
                    'paid': AppFormat.number(c.paidAmount),
                    'total': AppFormat.money(c.saleAmount),
                  },
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.caption.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            SizedBox(width: 6.w),
            Text(
              'representatives.profit_value'.tr(
                namedArgs: {'amount': AppFormat.number(c.profit)},
              ),
              style: AppTextTheme.caption.copyWith(
                color: signedColor(c.profit, positive: AppColors.success),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        if (!c.isCancelled) ...[
          SizedBox(height: 4.h),
          Text(
            'representatives.remaining_profit_value'.tr(
              namedArgs: {
                'remaining': AppFormat.money(c.remainingProfit),
                'collected': AppFormat.number(c.collectedProfit),
              },
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption.copyWith(
              color: signedColor(c.remainingProfit, positive: AppColors.orange),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        SizedBox(height: 6.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(4.r),
          child: LinearProgressIndicator(
            value: c.paidRatio,
            minHeight: 6.h,
            backgroundColor: AppColors.border,
            valueColor: AlwaysStoppedAnimation(
              c.hasOverdue ? AppColors.warning : AppColors.success,
            ),
          ),
        ),
      ],
    );
  }
}
