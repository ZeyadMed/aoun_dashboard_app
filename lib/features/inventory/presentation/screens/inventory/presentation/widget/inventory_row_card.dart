import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../clients/presentation/shared/client_avatar.dart';
import '../../../../../models/inventory_model.dart';
import '../../../../shared/inventory_card.dart';
import '../../../../shared/stock_level_chip.dart';
import 'inventory_row_sheet.dart';

/// صف في الجرد: أول حرف، واسم المنتج والمخزن، و Chip المتاح بلون حسب
/// الكمية. الضغط بيفتح التفاصيل.
///
/// للمندوب: تحت المتاح "رصيد المخزن بالكامل" (مش نصيبه).
class InventoryRowCard extends StatelessWidget {
  const InventoryRowCard({
    super.key,
    required this.row,
    this.showWarehouse = true,
  });

  final InventoryRow row;

  /// في تفاصيل المخزن اسم المخزن معروف فبيتخفي.
  final bool showWarehouse;

  @override
  Widget build(BuildContext context) {
    final isRep = getIt<PermissionsService>().isInventoryScopedToRepresentative;

    return InventoryCard(
      onTap: () => InventoryRowSheet.show(context, row),
      child: Row(
        children: [
          ClientAvatar(name: row.productName, size: 42),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.productName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.body2.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (showWarehouse)
                  Row(
                    children: [
                      Icon(
                        Icons.warehouse_outlined,
                        size: 13.sp,
                        color: AppColors.textHint,
                      ),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: Text(
                          row.warehouseName,
                          maxLines: 1,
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              QuantityChip(quantity: row.availableQuantity),
              if (isRep) ...[
                SizedBox(height: 4.h),
                Text(
                  'inventory.whole_warehouse_stock'.tr(),
                  style: AppTextTheme.caption.copyWith(fontSize: 10.sp),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
