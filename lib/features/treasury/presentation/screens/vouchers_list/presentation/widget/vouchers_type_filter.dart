import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/voucher_model.dart';
import '../logic/vouchers_bloc.dart';

/// الكل / قبض / صرف.
class VouchersTypeFilter extends StatelessWidget {
  const VouchersTypeFilter({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VouchersBloc, PagedState<Voucher>>(
      buildWhen: (p, c) => p.status != c.status,
      builder: (context, _) {
        final bloc = context.read<VouchersBloc>();
        final filter = bloc.filter;

        return Padding(
          padding: EdgeInsetsDirectional.only(
            start: context.contentHorizontalPadding(16.w),
            end: context.contentHorizontalPadding(16.w),
            bottom: 12.h,
          ),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<VoucherType?>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: null, label: _label('common.all'.tr())),
                ButtonSegment(
                  value: VoucherType.receipt,
                  label: _label(VoucherType.receipt.label),
                  icon: Icon(Icons.south_west, size: 16.sp),
                ),
                ButtonSegment(
                  value: VoucherType.payment,
                  label: _label(VoucherType.payment.label),
                  icon: Icon(Icons.north_east, size: 16.sp),
                ),
              ],
              selected: {filter.type},
              onSelectionChanged: (selection) => bloc.add(
                FilterVouchersEvent(
                  filter.copyWith(type: () => selection.first),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _label(String text) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: AppTextTheme.caption.copyWith(fontWeight: FontWeight.w600),
  );
}
