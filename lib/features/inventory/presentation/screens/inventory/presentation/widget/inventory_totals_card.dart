import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/inventory_model.dart';
import '../../../../shared/inventory_card.dart';
import '../logic/inventory_bloc.dart';

/// كارت الإجماليات من `inventory/totals` (بنفس فلاتر الليستة، على كل
/// الصفوف مش الصفحة الحالية). بيختفي لو الإجماليات لسه متحمّلتش أو فشلت.
class InventoryTotalsCard extends StatelessWidget {
  const InventoryTotalsCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InventoryBloc, PagedState<InventoryRow>>(
      builder: (context, _) {
        final totals = context.read<InventoryBloc>().totals?.grandTotal;
        if (totals == null) return const SizedBox.shrink();
        return InventoryTotalsView(totals: totals);
      },
    );
  }
}

/// الأرقام نفسها: سطرين × 3.
class InventoryTotalsView extends StatelessWidget {
  const InventoryTotalsView({super.key, required this.totals});

  final InventoryTotals totals;

  @override
  Widget build(BuildContext context) {
    final profit = totals.totalProfit;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.mainLight,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: AppColors.mainAppColor.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8.h,
        children: [
          Text(
            'inventory.totals_title'.tr(
              namedArgs: {'count': AppFormat.integer(totals.productsCount)},
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption.copyWith(
              color: AppColors.mainAppColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          Row(
            children: [
              Expanded(
                child: InventoryFigure(
                  label: 'inventory.available'.tr(),
                  value: AppFormat.number(totals.availableQuantity),
                ),
              ),
              Expanded(
                child: InventoryFigure(
                  label: 'inventory.stock_value'.tr(),
                  value: AppFormat.compactMoney(totals.stockValue),
                ),
              ),
              Expanded(
                child: InventoryFigure(
                  label: 'inventory.profit'.tr(),
                  value: AppFormat.compactMoney(profit),
                  color: profit < 0 ? AppColors.error : AppColors.success,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: InventoryFigure(
                  label: 'inventory.purchased'.tr(),
                  value: AppFormat.number(totals.purchasedQuantity),
                ),
              ),
              Expanded(
                child: InventoryFigure(
                  label: 'inventory.sold'.tr(),
                  value: AppFormat.number(totals.soldQuantity),
                ),
              ),
              Expanded(
                child: InventoryFigure(
                  label: 'inventory.sales_value'.tr(),
                  value: AppFormat.compactMoney(totals.salesValue),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
