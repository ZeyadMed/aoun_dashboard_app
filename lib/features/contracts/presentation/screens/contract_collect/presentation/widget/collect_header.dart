import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/contract_details_model.dart';

/// اسم العميل، رقم العقد، المتبقي على العقد، والمتأخر بالأحمر.
///
/// في التعديل بيظهر فوقهم "تعديل دفعة {رقم السند}".
class CollectHeader extends StatelessWidget {
  const CollectHeader({super.key, required this.details, this.voucherNumber});

  final ContractDetails details;

  /// موجود في التعديل بس.
  final String? voucherNumber;

  @override
  Widget build(BuildContext context) {
    final summary = details.summary;

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.mainLight,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: AppColors.mainAppColor.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (voucherNumber != null) ...[
            Text(
              'installments.edit_title'.tr(namedArgs: {'no': voucherNumber!}),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.caption.copyWith(
                color: AppColors.mainAppColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 8.h),
          ],
          Row(
            children: [
              Icon(
                Icons.person_outline,
                size: 20.sp,
                color: AppColors.mainAppColor,
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: Text(
                  details.client.fullName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.body1.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                'contracts.contract_no'.tr(namedArgs: {'id': '${details.id}'}),
                style: AppTextTheme.caption.copyWith(
                  color: AppColors.mainAppColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Text(
            'installments.remaining_on_contract'.tr(
              namedArgs: {'amount': AppFormat.money(summary.totalRemaining)},
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.w600),
          ),
          if (summary.overdueAmount > 0) ...[
            SizedBox(height: 4.h),
            Text(
              'installments.overdue_amount'.tr(
                namedArgs: {'amount': AppFormat.money(summary.overdueAmount)},
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.body2.copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
