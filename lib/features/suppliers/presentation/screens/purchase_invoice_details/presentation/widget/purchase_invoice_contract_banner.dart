import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';

/// "هذه الفاتورة مرتبطة بالعقد #…، عدّلها من شاشة العقد" وزرار يفتح العقد.
/// التعديل والحذف بيتقفلوا (السيرفر بيرفضهم أصلاً).
class PurchaseInvoiceContractBanner extends StatelessWidget {
  const PurchaseInvoiceContractBanner({super.key, required this.contractId});

  final int contractId;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(12.w, 10.h, 6.w, 10.h),
      decoration: BoxDecoration(
        color: AppColors.infoLight,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.link, size: 20.sp, color: AppColors.info),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              'purchase_invoices.linked_contract'.tr(
                namedArgs: {'id': '$contractId'},
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.caption.copyWith(
                color: AppColors.info,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: () =>
                context.push(AppRouter.contractDetailsPath(contractId)),
            child: Text(
              'treasury_common.open_contract'.tr(),
              style: AppTextTheme.caption.copyWith(
                color: AppColors.info,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
