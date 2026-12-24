import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import 'voucher_form_controller.dart';

/// قبض (أخضر) / صرف (أحمر) — كبير فوق الفورم.
///
/// مع الحساب الفرعي المعنى معكوس، فالنصوص بتبقى "صرف للحساب الفرعي"
/// (`Receipt`) و"استلام من الحساب الفرعي" (`Payment`)، واللون حسب
/// اتجاه الفلوس في الخزنة.
class VoucherTypeSelector extends StatelessWidget {
  const VoucherTypeSelector({super.key, required this.controller});

  final VoucherFormController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final subAccount = c.partyType == TreasuryPartyType.subAccount;
    final color = c.isOutflow ? AppColors.error : AppColors.success;

    String label(VoucherType type) {
      if (!subAccount) return type.label;
      return (type == VoucherType.receipt
              ? 'vouchers.sub_account_out'
              : 'vouchers.sub_account_in')
          .tr();
    }

    ButtonSegment<VoucherType> segment(VoucherType type, IconData icon) =>
        ButtonSegment(
          value: type,
          icon: Icon(icon, size: 18.sp),
          label: Text(
            label(type),
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.bold),
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6.h,
      children: [
        SegmentedButton<VoucherType>(
          showSelectedIcon: false,
          segments: [
            segment(VoucherType.receipt, Icons.south_west),
            segment(VoucherType.payment, Icons.north_east),
          ],
          selected: {c.type},
          onSelectionChanged: (selection) => c.type = selection.first,
          style: SegmentedButton.styleFrom(
            selectedBackgroundColor: color,
            selectedForegroundColor: AppColors.whiteColor,
            foregroundColor: AppColors.textSecondary,
            minimumSize: Size.fromHeight(56.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
          ),
        ),
        if (subAccount)
          Text(
            'vouchers.sub_account_hint'.tr(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
          ),
      ],
    );
  }
}
