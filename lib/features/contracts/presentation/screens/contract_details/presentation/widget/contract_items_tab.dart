import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/contract_details_model.dart';
import 'contract_tab_empty.dart';

/// تبويب "الأصناف": المنتج والمخزن والكمية، وسعر الشراء للأدمن بس.
class ContractItemsTab extends StatelessWidget {
  const ContractItemsTab({super.key, required this.details});

  final ContractDetails details;

  @override
  Widget build(BuildContext context) {
    final items = details.items;

    if (items.isEmpty) {
      return ContractTabEmpty(
        icon: Icons.inventory_2_outlined,
        message: 'contracts.no_items'.tr(),
      );
    }

    final horizontal = context.contentHorizontalPadding(16.w);
    final showCost = getIt<PermissionsService>().canViewPurchasePrice;

    return SliverPadding(
      padding: EdgeInsetsDirectional.fromSTEB(horizontal, 12.h, horizontal, 0),
      sliver: SliverList.list(
        children: [
          for (final item in items) ...[
            _ItemCard(item: item, showCost: showCost),
            SizedBox(height: 8.h),
          ],
          if (showCost)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
              decoration: BoxDecoration(
                color: AppColors.bgTertiary,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'contracts.total_cost'.tr(),
                      style: AppTextTheme.caption.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    AppFormat.money(details.totalCost),
                    style: AppTextTheme.body2.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({required this.item, required this.showCost});

  final ContractLineItem item;
  final bool showCost;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36.r,
            height: 36.r,
            decoration: const BoxDecoration(
              color: AppColors.mainLight,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.inventory_2_outlined,
              size: 18.sp,
              color: AppColors.mainAppColor,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.body2.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (item.warehouseName != null) ...[
                  SizedBox(height: 2.h),
                  Text(
                    item.warehouseName!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                  ),
                ],
                if (showCost) ...[
                  SizedBox(height: 4.h),
                  Text(
                    'contracts.unit_cost'.tr(
                      namedArgs: {
                        'price': AppFormat.money(item.purchasePrice),
                        'total': AppFormat.money(
                          item.purchasePrice * item.quantity,
                        ),
                      },
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            '× ${AppFormat.number(item.quantity)}',
            style: AppTextTheme.body2.copyWith(
              color: AppColors.mainAppColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
