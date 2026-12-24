import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../models/supplier_statement_model.dart';
import '../../../../shared/supplier_stat_tile.dart';

/// 4 كروت: عدد الفواتير، والمشتريات، والمدفوع، والمتبقي (أكبرهم وبالأحمر).
class SupplierStatementKpis extends StatelessWidget {
  const SupplierStatementKpis({super.key, required this.summary});

  final SupplierStatementSummary summary;

  @override
  Widget build(BuildContext context) {
    final remaining = summary.totalRemaining;

    return SupplierStatsGrid(
      tiles: [
        SupplierStatTile(
          label: 'suppliers.invoices_count'.tr(),
          value: AppFormat.integer(summary.invoicesCount),
          icon: Icons.receipt_long_outlined,
        ),
        SupplierStatTile(
          label: 'suppliers.total_purchases'.tr(),
          value: AppFormat.money(summary.totalPurchases),
          icon: Icons.shopping_cart_outlined,
        ),
        SupplierStatTile(
          label: 'suppliers.total_paid'.tr(),
          value: AppFormat.money(summary.totalPaid),
          icon: Icons.check_circle_outline,
          color: AppColors.success,
        ),
        SupplierStatTile(
          label: 'suppliers.total_remaining'.tr(),
          value: AppFormat.money(remaining),
          icon: Icons.account_balance_wallet_outlined,
          color: remaining > 0 ? AppColors.error : AppColors.success,
          emphasized: true,
        ),
      ],
    );
  }
}
