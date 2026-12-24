import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/extensions/extensions.dart';
import '../../../../core/helpers/helpers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../models/purchase_invoice_request.dart';

/// إيصال بسيط بعد الدفعة المباشرة: المبلغ، و"المستحق قبل ← بعد".
class SupplierPaymentReceipt extends StatelessWidget {
  const SupplierPaymentReceipt({
    super.key,
    required this.receipt,
    this.edited = false,
  });

  final SupplierPaymentResult receipt;
  final bool edited;

  @override
  Widget build(BuildContext context) {
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: context.isTablet ? 600 : double.infinity,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsetsDirectional.fromSTEB(16.w, 0, 16.w, 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AppSheetHeader(title: ' ', showClose: false),
              Icon(Icons.check_circle, size: 56.sp, color: AppColors.success),
              SizedBox(height: 10.h),
              Text(
                (edited ? 'suppliers.payment_updated' : 'suppliers.payment_done')
                    .tr(),
                textAlign: TextAlign.center,
                style: AppTextTheme.h4,
              ),
              SizedBox(height: 4.h),
              Text(
                AppFormat.money(receipt.amount),
                textAlign: TextAlign.center,
                style: AppTextTheme.h2.copyWith(color: AppColors.success),
              ),
              SizedBox(height: 16.h),
              _OwedRow(
                before: receipt.supplierOwedBefore,
                after: receipt.supplierOwedAfter,
              ),
              SizedBox(height: 12.h),
              AppInfoCard(
                rows: [
                  if (receipt.voucherNumber.isNotEmpty)
                    AppInfoRowData(
                      Icons.tag,
                      'suppliers.voucher_number'.tr(),
                      receipt.voucherNumber,
                      isLtr: true,
                    ),
                  if (receipt.treasuryName != null)
                    AppInfoRowData(
                      Icons.account_balance_outlined,
                      'treasury_common.treasury'.tr(),
                      receipt.treasuryName!,
                    ),
                  AppInfoRowData(
                    Icons.event_outlined,
                    'treasury_common.date'.tr(),
                    AppFormat.date(receipt.date),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              AppSubmitButton(
                label: 'common.close'.tr(),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "المستحق: 27,000 ← 22,000".
class _OwedRow extends StatelessWidget {
  const _OwedRow({required this.before, required this.after});

  final num before;
  final num after;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.bgTertiary,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        children: [
          Text('suppliers.owed_before_after'.tr(), style: AppTextTheme.caption),
          SizedBox(height: 6.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  AppFormat.money(before),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.body1.copyWith(
                    color: AppColors.textSecondary,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.w),
                child: Icon(
                  Icons.arrow_forward,
                  size: 18.sp,
                  color: AppColors.textHint,
                ),
              ),
              Flexible(
                child: Text(
                  AppFormat.money(after),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.body1.copyWith(
                    fontWeight: FontWeight.bold,
                    color: after > 0 ? AppColors.error : AppColors.success,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
