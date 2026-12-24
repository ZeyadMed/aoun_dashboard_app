import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../models/voucher_model.dart';
import '../logic/vouchers_bloc.dart';

/// زرار في الـ AppBar بيبدّل الترتيب: بتاريخ السند (`sortBy=date`) أو
/// بالأحدث في الإنشاء (الافتراضي).
class VouchersSortAction extends StatelessWidget {
  const VouchersSortAction({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VouchersBloc, PagedState<Voucher>>(
      buildWhen: (p, c) => p.status != c.status,
      builder: (context, _) {
        final bloc = context.read<VouchersBloc>();
        final byDate = bloc.filter.sortByDate;

        return IconButton(
          tooltip:
              (byDate ? 'vouchers.sort_by_created' : 'vouchers.sort_by_date')
                  .tr(),
          isSelected: byDate,
          onPressed: () => bloc.add(
            FilterVouchersEvent(bloc.filter.copyWith(sortByDate: !byDate)),
          ),
          icon: Icon(Icons.sort, size: 22.sp),
          selectedIcon: Icon(
            Icons.event_note,
            size: 22.sp,
            color: AppColors.mainAppColor,
          ),
        );
      },
    );
  }
}
