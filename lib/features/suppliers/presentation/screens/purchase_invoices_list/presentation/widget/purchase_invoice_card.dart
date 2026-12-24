import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/purchase_invoice_model.dart';
import '../../../../shared/purchase_invoice_badges.dart';

/// كارت فاتورة: الرقم والنوع والحالة، والمورد والأصناف، والتاريخ
/// والإجمالي والمتبقي. المسودة بتظهر شفافة شوية.
class PurchaseInvoiceCard extends StatelessWidget {
  const PurchaseInvoiceCard({
    super.key,
    required this.invoice,
    required this.onTap,
  });

  final PurchaseInvoiceListItem invoice;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDraft = invoice.status == PurchaseInvoiceStatus.draft;
    final showOwner =
        getIt<PermissionsService>().canAssignPurchaseRepresentative;
    final owner = invoice.representativeName;

    return Opacity(
      opacity: isDraft ? 0.7 : 1,
      child: Material(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(14.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14.r),
          child: Container(
            padding: EdgeInsets.all(14.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(
                color: isDraft ? AppColors.borderDark : AppColors.border,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6.h,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        invoice.invoiceNumber,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextTheme.body1.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    PurchaseInvoiceTypeChip(isDirect: invoice.isDirect),
                    SizedBox(width: 6.w),
                    PurchaseInvoiceStatusChip(status: invoice.status),
                  ],
                ),
                Text(
                  invoice.supplierName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.w600),
                ),
                if (invoice.itemsSummary.isNotEmpty)
                  Text(
                    invoice.itemsSummary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.caption,
                  ),
                if (showOwner && owner != null)
                  Text(
                    'purchase_invoices.owner'.tr(namedArgs: {'name': owner}),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                  ),
                const Divider(height: 8),
                Row(
                  children: [
                    Icon(Icons.event_outlined, size: 14.sp, color: AppColors.textHint),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Text(
                        AppFormat.date(invoice.invoiceDate),
                        style: AppTextTheme.caption,
                      ),
                    ),
                    _Amount(
                      label: 'purchase_invoices.total'.tr(),
                      value: invoice.totalAmount,
                    ),
                    SizedBox(width: 14.w),
                    _Amount(
                      label: 'purchase_invoices.remaining'.tr(),
                      value: invoice.remainingAmount,
                      color: invoice.remainingAmount > 0
                          ? AppColors.error
                          : AppColors.success,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Amount extends StatelessWidget {
  const _Amount({required this.label, required this.value, this.color});

  final String label;
  final num value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(label, style: AppTextTheme.caption.copyWith(fontSize: 11.sp)),
        Text(
          AppFormat.money(value),
          style: AppTextTheme.body2.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
