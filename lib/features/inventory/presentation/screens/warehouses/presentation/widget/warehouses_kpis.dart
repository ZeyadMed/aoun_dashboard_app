import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../suppliers/presentation/shared/supplier_stat_tile.dart';
import '../../../../../models/warehouse_model.dart';

/// 3 كروت فوق الملخص (مجموع المخازن): قيمة المخزون، والمتاح، والربح.
///
/// للمندوب: تحتهم توضيح إن الربح نشاطه هو والمتاح والقيمة رصيد المخزن كله.
class WarehousesKpis extends StatelessWidget {
  const WarehousesKpis({super.key, required this.totals});

  final WarehousesTotals totals;

  @override
  Widget build(BuildContext context) {
    final isRep = getIt<PermissionsService>().isInventoryScopedToRepresentative;
    final profit = totals.totalProfit;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SupplierStatsGrid(
          tabletColumns: 3,
          wideLast: true,
          tiles: [
            SupplierStatTile(
              label: 'warehouses.kpi_stock_value'.tr(),
              value: AppFormat.money(totals.stockValue),
              icon: Icons.account_balance_wallet_outlined,
            ),
            SupplierStatTile(
              label: 'warehouses.kpi_available'.tr(),
              value: AppFormat.number(totals.availableQuantity),
              icon: Icons.inventory_2_outlined,
              color: AppColors.accentTeal,
            ),
            SupplierStatTile(
              label: 'warehouses.kpi_profit'.tr(),
              value: AppFormat.money(profit),
              icon: Icons.trending_up_rounded,
              color: profit < 0 ? AppColors.error : AppColors.success,
              emphasized: true,
            ),
          ],
        ),
        if (isRep) ...[
          SizedBox(height: 6.h),
          Text(
            'warehouses.rep_note'.tr(),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption.copyWith(
              color: AppColors.mainAppColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}
