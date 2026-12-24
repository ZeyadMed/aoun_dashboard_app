import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../models/inventory_model.dart';
import '../logic/inventory_bloc.dart';
import 'inventory_filter_sheet.dart';

/// زرار الفلاتر في الـ AppBar — عليه نقطة لو فيه فلتر مفعّل.
class InventoryFilterAction extends StatelessWidget {
  const InventoryFilterAction({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InventoryBloc, PagedState<InventoryRow>>(
      builder: (context, _) {
        final active = !context.read<InventoryBloc>().filter.isEmpty;
        return IconButton(
          tooltip: 'inventory.filters'.tr(),
          onPressed: () => InventoryFilterSheet.show(context),
          icon: Badge(
            isLabelVisible: active,
            smallSize: 8.r,
            backgroundColor: AppColors.error,
            child: Icon(Icons.tune_rounded, size: 24.sp),
          ),
        );
      },
    );
  }
}
