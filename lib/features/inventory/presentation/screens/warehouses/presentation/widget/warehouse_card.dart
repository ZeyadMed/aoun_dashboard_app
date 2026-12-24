import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/warehouse_model.dart';
import '../../../../shared/inventory_card.dart';
import '../../../../shared/warehouse_status_chip.dart';

/// كارت مخزن في الملخص: الاسم و Chip الحالة والموقع، ونسبة البيع (مخفية
/// للمندوب)، و4 أرقام (المتاح، القيمة، المباع، الربح)، و Badge "يحتاج
/// إعادة تخزين".
class WarehouseCard extends StatelessWidget {
  const WarehouseCard({super.key, required this.item, required this.onTap});

  final WarehouseSummary item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final warehouse = item.warehouse;
    // للمندوب المباع نشاطه هو والمتاح رصيد المخزن كله، فالنسبة مضللة.
    final showProgress =
        !getIt<PermissionsService>().isInventoryScopedToRepresentative;

    return InventoryCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.r),
                decoration: BoxDecoration(
                  color: AppColors.mainLight,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(
                  Icons.warehouse_outlined,
                  size: 22.sp,
                  color: AppColors.mainAppColor,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      warehouse.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.body1.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      warehouse.location ?? 'warehouses.no_location'.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.caption,
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              WarehouseStatusChip(
                isActive: warehouse.isActive,
                status: item.status,
                soldPercent: item.soldPercent,
              ),
            ],
          ),
          if (showProgress) ...[
            SizedBox(height: 12.h),
            _SoldProgress(item: item),
          ],
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: InventoryFigure(
                  label: 'warehouses.available'.tr(),
                  value: AppFormat.number(item.availableQuantity),
                ),
              ),
              Expanded(
                child: InventoryFigure(
                  label: 'warehouses.value'.tr(),
                  value: AppFormat.compactMoney(item.stockValue),
                ),
              ),
              Expanded(
                child: InventoryFigure(
                  label: 'warehouses.sold'.tr(),
                  value: AppFormat.number(item.soldQuantity),
                ),
              ),
              Expanded(
                child: InventoryFigure(
                  label: 'warehouses.profit'.tr(),
                  value: AppFormat.compactMoney(item.totalProfit),
                  color: item.totalProfit < 0
                      ? AppColors.error
                      : AppColors.success,
                ),
              ),
            ],
          ),
          if (item.needsRestock) ...[
            SizedBox(height: 10.h),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppChip(
                label: 'warehouses.needs_restock'.tr(),
                icon: Icons.warning_amber_rounded,
                color: AppColors.orange,
                background: AppColors.orangeLight,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SoldProgress extends StatelessWidget {
  const _SoldProgress({required this.item});

  final WarehouseSummary item;

  @override
  Widget build(BuildContext context) {
    final color = item.soldPercent >= 90
        ? AppColors.error
        : item.soldPercent >= 80
        ? AppColors.orange
        : AppColors.mainAppColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'warehouses.sold_percent'.tr(),
                style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
              ),
            ),
            Text(
              AppFormat.percent(item.soldPercent),
              style: AppTextTheme.caption.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        SizedBox(height: 4.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(4.r),
          child: LinearProgressIndicator(
            value: item.soldRatio,
            minHeight: 6.h,
            backgroundColor: AppColors.bgTertiary,
            color: color,
          ),
        ),
      ],
    );
  }
}
