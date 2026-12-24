import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/stock_alert_model.dart';
import '../../../../shared/inventory_card.dart';
import '../../../../shared/stock_level_chip.dart';

/// كارت تنبيه: اسم المنتج و Chip المستوى، والكمية بخط كبير، و Chip لكل
/// مخزن ("المعادي: 2")، وزرار "طلب شراء" (فاتورة شراء جديدة بالمنتج).
class StockAlertCard extends StatelessWidget {
  const StockAlertCard({super.key, required this.alert});

  final StockAlert alert;

  @override
  Widget build(BuildContext context) {
    final (color, _) = StockLevelColors.of(alert.level);
    final canOrder = getIt<PermissionsService>().canManagePurchaseInvoices;

    return InventoryCard(
      onTap: getIt<PermissionsService>().canViewProducts
          ? () => context.push(AppRouter.productDetailsPath(alert.productId))
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      alert.productName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.body1.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    StockLevelChip(level: alert.level),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    AppFormat.number(alert.totalQuantity),
                    style: AppTextTheme.h2.copyWith(color: color),
                  ),
                  Text(
                    'stock_alerts.quantity'.tr(),
                    style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 10.h),
          _Breakdown(items: alert.warehouseBreakdown),
          if (canOrder) ...[
            SizedBox(height: 10.h),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: OutlinedButton.icon(
                onPressed: () => context.push(
                  AppRouter.purchaseInvoiceCreatePath(
                    productId: alert.productId,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.mainAppColor,
                  side: const BorderSide(color: AppColors.mainAppColor),
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 6.h,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
                icon: Icon(Icons.add_shopping_cart_rounded, size: 18.sp),
                label: Text(
                  'stock_alerts.request_purchase'.tr(),
                  style: AppTextTheme.caption.copyWith(
                    color: AppColors.mainAppColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Chips صغيرة لكل مخزن. فاضية = المنتج عمره ما دخل أي مخزن.
class _Breakdown extends StatelessWidget {
  const _Breakdown({required this.items});

  final List<WarehouseQuantity> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Text(
        'stock_alerts.never_stocked'.tr(),
        style: AppTextTheme.caption.copyWith(color: AppColors.textHint),
      );
    }
    return Wrap(
      spacing: 6.w,
      runSpacing: 6.h,
      children: [
        for (final w in items)
          AppChip(
            label: 'stock_alerts.warehouse_qty'.tr(
              namedArgs: {
                'name': w.warehouseName,
                'qty': AppFormat.number(w.quantity),
              },
            ),
            icon: Icons.warehouse_outlined,
            color: AppColors.textSecondary,
            background: AppColors.bgTertiary,
          ),
      ],
    );
  }
}
