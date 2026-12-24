import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/inventory_model.dart';
import '../logic/inventory_bloc.dart';

/// SegmentedButton فلتر الكمية: الكل / متاح / نفد.
class InventoryStockSegments extends StatelessWidget {
  const InventoryStockSegments({super.key});

  static String labelOf(InventoryStockFilter f) => switch (f) {
    InventoryStockFilter.all => 'inventory.stock_all'.tr(),
    InventoryStockFilter.available => 'inventory.stock_available'.tr(),
    InventoryStockFilter.unavailable => 'inventory.stock_unavailable'.tr(),
  };

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InventoryBloc, PagedState<InventoryRow>>(
      builder: (context, _) {
        final bloc = context.read<InventoryBloc>();
        return SegmentedButton<InventoryStockFilter>(
          expandedInsets: EdgeInsets.zero,
          showSelectedIcon: false,
          selected: {bloc.filter.stock},
          onSelectionChanged: (set) => bloc.add(
            ChangeInventoryFilterEvent(bloc.filter.copyWith(stock: set.first)),
          ),
          style: SegmentedButton.styleFrom(
            selectedBackgroundColor: AppColors.mainLight,
            selectedForegroundColor: AppColors.mainAppColor,
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 6.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.r),
            ),
          ),
          segments: [
            for (final f in InventoryStockFilter.values)
              ButtonSegment<InventoryStockFilter>(
                value: f,
                label: Text(
                  labelOf(f),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.caption.copyWith(fontSize: 12.sp),
                ),
              ),
          ],
        );
      },
    );
  }
}
