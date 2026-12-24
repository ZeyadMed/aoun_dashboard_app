import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/helpers/helpers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../suppliers/presentation/shared/supplier_stat_tile.dart';

/// إجماليات التوزيع: إجمالي الأرباح، ونصيب المساهمين، ونصيب الشركة من
/// المساهمين، وربح الشركة من رصيدها (لو موجود)، وإجمالي الشركة.
class ProfitTotalsGrid extends StatelessWidget {
  const ProfitTotalsGrid({
    super.key,
    required this.totalAmount,
    required this.shareholdersShare,
    required this.companyShare,
    this.companyOwnProfit,
    this.shareholdersLabel = 'shareholders.total_shareholders_share',
  });

  final num totalAmount;
  final num shareholdersShare;
  final num companyShare;
  final num? companyOwnProfit;

  /// مفتاح ترجمة.
  final String shareholdersLabel;

  @override
  Widget build(BuildContext context) {
    final own = companyOwnProfit;
    return SupplierStatsGrid(
      tabletColumns: own == null ? 3 : 5,
      wideLast: own != null,
      tiles: [
        SupplierStatTile(
          label: 'shareholders.total_profits'.tr(),
          value: AppFormat.money(totalAmount),
          icon: Icons.trending_up_rounded,
          color: AppColors.success,
        ),
        SupplierStatTile(
          label: shareholdersLabel.tr(),
          value: AppFormat.money(shareholdersShare),
          icon: Icons.groups_outlined,
        ),
        SupplierStatTile(
          label: 'shareholders.total_company_share'.tr(),
          value: AppFormat.money(companyShare),
          icon: Icons.percent_rounded,
          color: AppColors.info,
        ),
        if (own != null) ...[
          SupplierStatTile(
            label: 'shareholders.company_own_profit'.tr(),
            value: AppFormat.money(own),
            icon: Icons.business_outlined,
            color: AppColors.info,
          ),
          SupplierStatTile(
            label: 'shareholders.company_total'.tr(),
            value: AppFormat.money(companyShare + own),
            icon: Icons.account_balance_outlined,
            emphasized: true,
          ),
        ],
      ],
    );
  }
}
