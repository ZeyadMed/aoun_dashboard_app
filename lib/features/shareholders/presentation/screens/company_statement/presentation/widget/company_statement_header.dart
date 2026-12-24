import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../suppliers/presentation/shared/supplier_stat_tile.dart';
import '../../../../../models/statement_models.dart';
import '../../../../shared/notice_banner.dart';

/// "رصيد الشركة" بخط كبير (أحمر لو سالب)، و Chip برتقالي للربح المعلّق،
/// والوارد والمنصرف والصافي، وتحذير لو فيه فرق مش متفسّر.
class CompanyStatementHeader extends StatelessWidget {
  const CompanyStatementHeader({super.key, required this.statement});

  final CompanyStatement statement;

  @override
  Widget build(BuildContext context) {
    final s = statement;
    final negative = s.currentBalance < 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12.h,
      children: [
        Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: negative ? AppColors.errorLight : AppColors.infoLight,
            borderRadius: BorderRadius.circular(14.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6.h,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.business_rounded,
                    size: 20.sp,
                    color: negative ? AppColors.error : AppColors.info,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    'shareholders.company_balance'.tr(),
                    style: AppTextTheme.body2,
                  ),
                ],
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  AppFormat.money(s.currentBalance),
                  style: AppTextTheme.h2.copyWith(
                    color: negative ? AppColors.error : AppColors.textPrimary,
                  ),
                ),
              ),
              if (s.pendingProfit != 0)
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.orangeLight,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    'shareholders.pending_profit_chip'.tr(
                      namedArgs: {'amount': AppFormat.money(s.pendingProfit)},
                    ),
                    style: AppTextTheme.caption.copyWith(
                      color: AppColors.orange,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
        ),
        SupplierStatsGrid(
          tabletColumns: 3,
          wideLast: true,
          tiles: [
            SupplierStatTile(
              label: 'shareholders.total_received'.tr(),
              value: AppFormat.money(s.totalReceived),
              icon: Icons.arrow_downward_rounded,
              color: AppColors.success,
            ),
            SupplierStatTile(
              label: 'shareholders.total_paid'.tr(),
              value: AppFormat.money(s.totalPaid),
              icon: Icons.arrow_upward_rounded,
              color: AppColors.error,
            ),
            SupplierStatTile(
              label: 'shareholders.net_balance'.tr(),
              value: AppFormat.money(s.netBalance),
              icon: Icons.account_balance_wallet_outlined,
              emphasized: true,
            ),
          ],
        ),
        if (s.unexplainedDifference != 0)
          NoticeBanner.warning(
            text: 'shareholders.unexplained_difference'.tr(
              namedArgs: {'amount': AppFormat.money(s.unexplainedDifference)},
            ),
          ),
      ],
    );
  }
}
