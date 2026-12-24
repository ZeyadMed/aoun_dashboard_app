import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../shared/transfers/logic/treasury_transfers_bloc.dart';
import 'transfers_filter_sheet.dart';

/// زرار الفلاتر في الـ AppBar، وعليه نقطة لو فيه فلتر شغّال.
class TransfersFilterButton extends StatelessWidget {
  const TransfersFilterButton({super.key});

  Future<void> _open(BuildContext context) async {
    final bloc = context.read<TreasuryTransfersBloc>();
    final filter = await TransfersFilterSheet.show(context, bloc.filter);
    if (filter != null && filter != bloc.filter) {
      bloc.add(FilterTransfersEvent(filter));
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = !context.select(
      (TreasuryTransfersBloc b) => b.filter.isEmpty,
    );

    return IconButton(
      tooltip: 'treasury_common.filters'.tr(),
      onPressed: () => _open(context),
      icon: Badge(
        isLabelVisible: active,
        smallSize: 8.r,
        backgroundColor: AppColors.error,
        child: Icon(Icons.filter_list_rounded, size: 24.sp),
      ),
    );
  }
}
