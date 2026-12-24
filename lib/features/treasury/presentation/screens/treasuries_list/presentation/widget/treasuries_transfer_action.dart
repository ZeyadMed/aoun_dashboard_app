import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../shared/transfers/transfer_form_sheet.dart';

/// زرار "تحويل" في الـ AppBar — بيفتح فورم التحويل بين خزنتين.
/// لـ `Treasury.FullAccess` بس.
class TreasuriesTransferAction extends StatelessWidget {
  const TreasuriesTransferAction({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(end: 4.w),
      child: TextButton.icon(
        onPressed: () => TransferFormSheet.show(context),
        style: TextButton.styleFrom(foregroundColor: AppColors.mainAppColor),
        icon: Icon(Icons.swap_horiz_rounded, size: 20.sp),
        label: Text(
          'treasuries.transfer'.tr(),
          maxLines: 1,
          style: AppTextTheme.body2.copyWith(
            color: AppColors.mainAppColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
