import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../data/blacklist_model_request.dart';

/// عقد متأخر جوه كارت العميل المتعثر. الضغط عليه بيفتح تفاصيل العقد.
class BlacklistContractTile extends StatelessWidget {
  const BlacklistContractTile({super.key, required this.contract});

  final BlacklistContract contract;

  @override
  Widget build(BuildContext context) {
    // العقود اللي فيها أكتر من منتج بيرجع لها `productNames` فاضي.
    final title = contract.hasProductNames
        ? contract.productNames
        : 'clients.contract_no'.tr(namedArgs: {'id': '${contract.contractId}'});

    return InkWell(
      onTap: () =>
          context.push(AppRouter.contractDetailsPath(contract.contractId)),
      borderRadius: BorderRadius.circular(10.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: AppColors.bgPrimary,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.body2.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    'clients.overdue_installments'.tr(
                      namedArgs: {
                        'count': '${contract.overdueInstallmentsCount}',
                      },
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.caption,
                  ),
                  if (contract.lastDueDate != null)
                    Text(
                      'clients.last_due_date'.tr(
                        namedArgs: {
                          'date': AppFormat.date(contract.lastDueDate),
                        },
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.caption.copyWith(
                        color: AppColors.textHint,
                        fontSize: 11.sp,
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Text(
              AppFormat.money(contract.totalOverdueAmount),
              style: AppTextTheme.body2.copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(width: 4.w),
            // `chevron_right` بيتعكس تلقائياً في RTL فبيشاور لقدّام (شمال).
            Icon(
              Icons.chevron_right,
              size: 18.sp,
              color: AppColors.textHint,
            ),
          ],
        ),
      ),
    );
  }
}
