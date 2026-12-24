import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/product_model.dart';
import '../../../../shared/inventory_card.dart';

/// الاسم والحالة، وكارت الأسعار، والتصنيف والوصف وتاريخ الإضافة.
class ProductInfoSection extends StatelessWidget {
  const ProductInfoSection({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final profit = product.profit;
    final description = product.description;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14.h,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                product.name,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.h3,
              ),
            ),
            SizedBox(width: 8.w),
            AppChip(
              label:
                  (product.isActive ? 'products.active' : 'products.inactive')
                      .tr(),
              color: product.isActive
                  ? AppColors.success
                  : AppColors.textSecondary,
              background: product.isActive
                  ? AppColors.successLight
                  : AppColors.bgTertiary,
            ),
          ],
        ),
        InventoryCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10.h,
            children: [
              Text(
                'products.prices'.tr(),
                style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.w700),
              ),
              Row(
                children: [
                  Expanded(
                    child: InventoryFigure(
                      label: 'products.purchase_price'.tr(),
                      value: AppFormat.money(product.purchasePrice),
                    ),
                  ),
                  Expanded(
                    child: InventoryFigure(
                      label: 'products.selling_price'.tr(),
                      value: AppFormat.money(product.sellingPrice),
                      color: AppColors.mainAppColor,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Expanded(
                    child: InventoryFigure(
                      label: 'products.profit_rate'.tr(),
                      value: AppFormat.percent(product.profitRatePercent),
                      color: profit < 0 ? AppColors.error : AppColors.success,
                    ),
                  ),
                  Expanded(
                    child: InventoryFigure(
                      label: 'products.profit'.tr(),
                      value: AppFormat.money(profit),
                      color: profit < 0 ? AppColors.error : AppColors.success,
                    ),
                  ),
                ],
              ),
              Text(
                'products.catalog_price_hint'.tr(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.caption.copyWith(
                  fontSize: 10.sp,
                  color: AppColors.textHint,
                ),
              ),
            ],
          ),
        ),
        AppInfoCard(
          rows: [
            AppInfoRowData(
              Icons.category_outlined,
              'products.category'.tr(),
              product.categoryName ?? 'products.no_category'.tr(),
            ),
            AppInfoRowData(
              Icons.notes_rounded,
              'products.description'.tr(),
              (description == null || description.isEmpty)
                  ? 'products.no_description'.tr()
                  : description,
            ),
            AppInfoRowData(
              Icons.event_outlined,
              'products.created_at'.tr(),
              AppFormat.date(product.createdAt),
              isLtr: true,
            ),
          ],
        ),
      ],
    );
  }
}
