import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/product_model.dart';
import '../../../../../models/stock_alert_model.dart';
import '../../../../shared/inventory_card.dart';
import '../../../../shared/stock_level_chip.dart';

/// كارت "الرصيد": الإجمالي في كل المخازن ومستواه، ورصيد كل مخزن.
///
/// `products/{id}` مفيهوش كمية — الرقم من `inventory/alerts`. المنتج
/// الموقوف مش بيظهر في التنبيهات ("غير متاح للمنتجات الموقوفة").
class ProductStockCard extends StatelessWidget {
  const ProductStockCard({
    super.key,
    required this.product,
    required this.stock,
    required this.loading,
    required this.failed,
    required this.onRetry,
  });

  final Product product;
  final StockAlert? stock;
  final bool loading;
  final bool failed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return InventoryCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10.h,
        children: [
          Row(
            children: [
              Icon(
                Icons.inventory_2_outlined,
                size: 18.sp,
                color: AppColors.mainAppColor,
              ),
              SizedBox(width: 6.w),
              Expanded(
                child: Text(
                  'products.stock_title'.tr(),
                  style: AppTextTheme.body2.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (product.isActive && stock != null)
                StockLevelChip(level: stock!.level),
            ],
          ),
          _content(),
        ],
      ),
    );
  }

  Widget _content() {
    if (!product.isActive) {
      return _Message(text: 'products.stock_inactive'.tr());
    }
    if (loading) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        child: const Center(child: CircularProgressIndicator.adaptive()),
      );
    }
    if (failed) {
      return Row(
        children: [
          Expanded(child: _Message(text: 'products.stock_failed'.tr())),
          TextButton(onPressed: onRetry, child: Text('common.retry'.tr())),
        ],
      );
    }

    final s = stock;
    if (s == null || s.warehouseBreakdown.isEmpty) {
      return _Message(text: 'products.stock_never'.tr());
    }

    final (color, _) = StockLevelColors.of(s.level);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8.h,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              AppFormat.number(s.totalQuantity),
              style: AppTextTheme.h2.copyWith(color: color),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: 4.h),
                child: Text(
                  'products.stock_total'.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.caption,
                ),
              ),
            ),
          ],
        ),
        Wrap(
          spacing: 6.w,
          runSpacing: 6.h,
          children: [
            for (final w in s.warehouseBreakdown)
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
        ),
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: AppTextTheme.caption.copyWith(color: AppColors.textHint),
    );
  }
}
