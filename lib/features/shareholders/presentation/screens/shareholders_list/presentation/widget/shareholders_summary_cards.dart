import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../suppliers/presentation/shared/supplier_stat_tile.dart';
import '../logic/shareholders_summary_bloc.dart';

/// 3 كروت فوق القائمة: رأس مال المساهمين، ورصيد الشركة (أحمر لو سالب،
/// والضغط عليه بيفتح كشف الشركة)، والإجمالي.
class ShareholdersSummaryCards extends StatelessWidget {
  const ShareholdersSummaryCards({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShareholdersSummaryBloc, ShareholdersSummaryState>(
      builder: (context, state) {
        final summary = state.data;
        if (summary == null) {
          if (state.status == Status.failure) {
            return Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => context.read<ShareholdersSummaryBloc>().add(
                  const LoadShareholdersSummaryEvent(),
                ),
                icon: Icon(Icons.refresh, size: 16.sp),
                label: Text(
                  'shareholders.summary_failed'.tr(),
                  style: AppTextTheme.caption,
                ),
              ),
            );
          }
          return Container(
            height: 70.h,
            decoration: BoxDecoration(
              color: AppColors.bgTertiary,
              borderRadius: BorderRadius.circular(12.r),
            ),
          );
        }

        final companyNegative = summary.companyBalance < 0;
        return SupplierStatsGrid(
          tabletColumns: 3,
          wideLast: true,
          tiles: [
            SupplierStatTile(
              label: 'shareholders.kpi_capital'.tr(
                namedArgs: {'count': '${summary.shareholdersCount}'},
              ),
              value: AppFormat.money(summary.totalShareholdersCapital),
              icon: Icons.groups_outlined,
            ),
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(12.r),
                onTap: () => context.push(AppRouter.companyProfitStatement),
                child: SupplierStatTile(
                  label: 'shareholders.kpi_company'.tr(),
                  value: AppFormat.money(summary.companyBalance),
                  icon: Icons.apartment_rounded,
                  color: companyNegative
                      ? AppColors.error
                      : AppColors.accentTeal,
                  emphasized: companyNegative,
                ),
              ),
            ),
            SupplierStatTile(
              label: 'shareholders.kpi_total'.tr(),
              value: AppFormat.money(summary.totalIncludingCompany),
              icon: Icons.account_balance_wallet_outlined,
              emphasized: true,
            ),
          ],
        );
      },
    );
  }
}
