import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/warehouse_model.dart';
import '../../../../shared/inventory_card.dart';
import '../../../../shared/warehouse_status_chip.dart';

/// اسم المخزن وحالته وموقعه.
///
/// نص الحالة من الملخص ("محدود" مثلاً) بيتعرض بس طول ما الحالة متغيّرتش
/// (بعد الإيقاف من التعديل بيبقى "غير نشط").
class WarehouseDetailsHeader extends StatelessWidget {
  const WarehouseDetailsHeader({
    super.key,
    required this.warehouse,
    this.summary,
  });

  final Warehouse warehouse;
  final WarehouseSummary? summary;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    final sameState = s != null && s.warehouse.isActive == warehouse.isActive;

    return InventoryCard(
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.r),
            decoration: BoxDecoration(
              color: AppColors.mainLight,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.warehouse_outlined,
              size: 24.sp,
              color: AppColors.mainAppColor,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  warehouse.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.h4,
                ),
                SizedBox(height: 2.h),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 14.sp,
                      color: AppColors.textHint,
                    ),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Text(
                        warehouse.location ?? 'warehouses.no_location'.tr(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextTheme.caption,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          WarehouseStatusChip(
            isActive: warehouse.isActive,
            status: sameState ? s.status : null,
            soldPercent: sameState ? s.soldPercent : 0,
          ),
        ],
      ),
    );
  }
}
