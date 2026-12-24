import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/contract_details_model.dart';

/// القسط القادم وزرار "تحصيل" — بيفتح شاشة التحصيل والمبلغ متعبّي.
///
/// الزرار محتاج `Clients.FullAccess`؛ من غيرها الكارت بيعرض القسط بس.
class NextInstallmentCard extends StatelessWidget {
  const NextInstallmentCard({
    super.key,
    required this.contractId,
    required this.installment,
  });

  final int contractId;
  final NextInstallment installment;

  @override
  Widget build(BuildContext context) {
    final horizontal = context.contentHorizontalPadding(16.w);
    final due = installment.dueDate;
    final isLate =
        due != null && due.isBefore(DateUtils.dateOnly(DateTime.now()));

    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        horizontal,
        12.h,
        horizontal,
        4.h,
      ),
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: isLate ? AppColors.errorLight : AppColors.mainLight,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: (isLate ? AppColors.error : AppColors.mainAppColor)
                .withValues(alpha: 0.25),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  isLate ? Icons.warning_amber_rounded : Icons.schedule,
                  size: 18.sp,
                  color: isLate ? AppColors.error : AppColors.mainAppColor,
                ),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    'contracts.next_installment'.tr(
                      namedArgs: {'n': '${installment.sequence}'},
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.body2.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isLate ? AppColors.error : AppColors.mainAppColor,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      AppFormat.money(installment.amount),
                      style: AppTextTheme.h3,
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                Text(
                  AppFormat.date(due),
                  style: AppTextTheme.caption.copyWith(
                    color: isLate ? AppColors.error : AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            if (getIt<PermissionsService>().canManageContracts) ...[
              SizedBox(height: 12.h),
              ElevatedButton.icon(
                onPressed: () => context.push(
                  AppRouter.contractCollectPath(
                    contractId,
                    amount: installment.amount,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.mainAppColor,
                  foregroundColor: Colors.white,
                  minimumSize: Size(double.infinity, 48.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                icon: Icon(Icons.payments_outlined, size: 20.sp),
                label: Text(
                  'contracts.collect'.tr(),
                  style: AppTextTheme.button,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
