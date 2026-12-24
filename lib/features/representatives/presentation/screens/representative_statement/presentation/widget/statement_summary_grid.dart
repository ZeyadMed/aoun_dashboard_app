import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../models/representative_statement_model.dart';
import '../../../../shared/representative_badges.dart';

/// 6 مربعات من الملخص: المبيعات، والربح (أحمر لو سالب)، والعقود (النشطة
/// من الإجمالي)، والعمولة الإجمالية، والمصروف، والمستحق (بلون مميز).
///
/// "الإدارة" ملهاش عمولة فبتظهر المربعات التلاتة الأولى بس.
class StatementSummaryGrid extends StatelessWidget {
  const StatementSummaryGrid({
    super.key,
    required this.summary,
    this.showCommission = true,
  });

  final StatementSummary summary;
  final bool showCommission;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    return RepresentativeStatGrid(
      tiles: [
        RepresentativeStatTile(
          label: 'representatives.total_sales'.tr(),
          value: AppFormat.money(s.totalSales),
          icon: Icons.point_of_sale_outlined,
          color: AppColors.info,
        ),
        RepresentativeStatTile(
          label: 'representatives.total_profit'.tr(),
          value: AppFormat.money(s.totalProfit),
          icon: Icons.trending_up,
          color: signedColor(s.totalProfit, positive: AppColors.success),
        ),
        RepresentativeStatTile(
          label: 'representatives.contracts_active_of_total'.tr(),
          value: '${AppFormat.integer(s.activeContractsCount)} / '
              '${AppFormat.integer(s.contractsCount)}',
          icon: Icons.description_outlined,
          color: AppColors.mainAppColor,
        ),
        if (showCommission) ...[
          RepresentativeStatTile(
            label: 'representatives.commission_total'.tr(),
            value: AppFormat.money(s.totalCommission),
            icon: Icons.savings_outlined,
            color: signedColor(s.totalCommission),
          ),
          RepresentativeStatTile(
            label: 'representatives.commission_paid'.tr(),
            value: AppFormat.money(s.paidCommission),
            icon: Icons.payments_outlined,
            color: AppColors.success,
          ),
          RepresentativeStatTile(
            label: 'representatives.commission_outstanding'.tr(),
            value: AppFormat.money(s.outstandingCommission),
            icon: Icons.hourglass_bottom,
            color: AppColors.mainAppColor,
            highlighted: true,
          ),
        ],
      ],
    );
  }
}
