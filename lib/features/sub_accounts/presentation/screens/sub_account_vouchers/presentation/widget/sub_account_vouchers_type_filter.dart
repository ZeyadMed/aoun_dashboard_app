import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../logic/sub_account_vouchers_bloc.dart';

/// الكل / صرف للحساب / توريد.
class SubAccountVouchersTypeFilter extends StatelessWidget {
  const SubAccountVouchersTypeFilter({super.key});

  /// `SegmentedButton` مبيقبلش `null` كقيمة، فـ [VoucherType.unknown] = الكل.
  static const VoucherType _all = VoucherType.unknown;

  @override
  Widget build(BuildContext context) {
    final type = context.select((SubAccountVouchersBloc b) => b.type) ?? _all;
    final padding = context.contentHorizontalPadding(16.w);

    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(padding, 0, padding, 10.h),
      child: SizedBox(
        width: double.infinity,
        child: SegmentedButton<VoucherType>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: _all,
              label: Text('common.all'.tr(), style: AppTextTheme.caption),
            ),
            ButtonSegment(
              value: VoucherType.receipt,
              icon: Icon(Icons.north_rounded, size: 16.sp),
              label: Text(
                'sub_accounts.voucher_disburse'.tr(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.caption,
              ),
            ),
            ButtonSegment(
              value: VoucherType.payment,
              icon: Icon(Icons.south_rounded, size: 16.sp),
              label: Text(
                'sub_accounts.voucher_collect'.tr(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.caption,
              ),
            ),
          ],
          selected: {type},
          onSelectionChanged: (s) {
            final picked = s.first;
            context.read<SubAccountVouchersBloc>().add(
              FilterSubAccountVouchersTypeEvent(picked == _all ? null : picked),
            );
          },
        ),
      ),
    );
  }
}
