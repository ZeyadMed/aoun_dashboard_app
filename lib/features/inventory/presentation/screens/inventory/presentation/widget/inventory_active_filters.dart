import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/inventory_model.dart';
import '../logic/inventory_bloc.dart';
import 'inventory_stock_segments.dart';

/// الفلاتر المفعّلة تحت البحث (Chips بتتشال بالـ ×).
class InventoryActiveFilters extends StatelessWidget {
  const InventoryActiveFilters({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InventoryBloc, PagedState<InventoryRow>>(
      builder: (context, _) {
        final bloc = context.read<InventoryBloc>();
        final filter = bloc.filter;
        if (filter.isEmpty) return const SizedBox.shrink();

        return Padding(
          padding: EdgeInsetsDirectional.only(
            start: context.contentHorizontalPadding(16.w),
            end: context.contentHorizontalPadding(16.w),
            bottom: 8.h,
          ),
          child: Wrap(
            spacing: 8.w,
            runSpacing: 6.h,
            children: [
              if (filter.warehouseId != null)
                _FilterChip(
                  icon: Icons.warehouse_outlined,
                  label: filter.warehouseName ?? '#${filter.warehouseId}',
                  onRemove: () => bloc.add(
                    ChangeInventoryFilterEvent(filter.withWarehouse(null)),
                  ),
                ),
              if (filter.stock != InventoryStockFilter.all)
                _FilterChip(
                  icon: Icons.inventory_2_outlined,
                  label: InventoryStockSegments.labelOf(filter.stock),
                  onRemove: () => bloc.add(
                    ChangeInventoryFilterEvent(
                      filter.copyWith(stock: InventoryStockFilter.all),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.icon,
    required this.label,
    required this.onRemove,
  });

  final IconData icon;
  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return InputChip(
      avatar: Icon(icon, size: 16.sp, color: AppColors.mainAppColor),
      label: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 180.w),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.caption.copyWith(color: AppColors.mainAppColor),
        ),
      ),
      backgroundColor: AppColors.mainLight,
      side: BorderSide.none,
      deleteIcon: Icon(Icons.close, size: 16.sp),
      deleteIconColor: AppColors.mainAppColor,
      onDeleted: onRemove,
      tooltip: 'common.delete'.tr(),
      visualDensity: VisualDensity.compact,
    );
  }
}
