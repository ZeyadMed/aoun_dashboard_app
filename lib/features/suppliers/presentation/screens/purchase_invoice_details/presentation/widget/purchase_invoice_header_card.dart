import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/purchase_invoice_model.dart';
import '../../../../shared/purchase_invoice_badges.dart';

/// كارت الرأس: المورد (الضغط عليه يفتح كشفه)، والنوع والحالة، والمخزن،
/// والتواريخ، وصاحب الفاتورة، والملاحظات. "متأخرة" لو الاستحقاق فات.
class PurchaseInvoiceHeaderCard extends StatelessWidget {
  const PurchaseInvoiceHeaderCard({super.key, required this.invoice});

  final PurchaseInvoiceDetails invoice;

  @override
  Widget build(BuildContext context) {
    final permissions = getIt<PermissionsService>();
    final notes = invoice.notes;

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10.h,
        children: [
          SelectableText(
            invoice.invoiceNumber,
            style: AppTextTheme.h3.copyWith(color: AppColors.textPrimary),
          ),
          Wrap(
            spacing: 6.w,
            runSpacing: 6.h,
            children: [
              PurchaseInvoiceTypeChip(isDirect: invoice.isDirect),
              PurchaseInvoiceStatusChip(status: invoice.status),
              if (invoice.isOverdue) const PurchaseInvoiceOverdueChip(),
            ],
          ),
          InkWell(
            onTap: permissions.canViewSuppliers && invoice.supplierId > 0
                ? () => context.push(
                    AppRouter.supplierStatementPath(invoice.supplierId),
                  )
                : null,
            borderRadius: BorderRadius.circular(10.r),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 4.h),
              child: Row(
                children: [
                  Icon(Icons.store_outlined, size: 20.sp, color: AppColors.mainAppColor),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'purchase_invoices.supplier'.tr(),
                          style: AppTextTheme.caption,
                        ),
                        Text(
                          invoice.supplierName,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextTheme.body1.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.mainAppColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_left, size: 20.sp, color: AppColors.textHint),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          _Info(
            icon: Icons.event_outlined,
            label: 'purchase_invoices.invoice_date'.tr(),
            value: AppFormat.date(invoice.invoiceDate),
          ),
          _Info(
            icon: Icons.event_available_outlined,
            label: 'purchase_invoices.due_date'.tr(),
            value: AppFormat.date(invoice.dueDate),
            valueColor: invoice.isOverdue ? AppColors.error : null,
          ),
          if (!invoice.isDirect && invoice.warehouseName.isNotEmpty)
            _Info(
              icon: Icons.warehouse_outlined,
              label: 'purchase_invoices.warehouse'.tr(),
              value: invoice.warehouseName,
            ),
          if (permissions.canAssignPurchaseRepresentative)
            _Info(
              icon: Icons.badge_outlined,
              label: 'purchase_invoices.owner_label'.tr(),
              value: invoice.representativeName ??
                  'treasury_common.management'.tr(),
            ),
          if (notes != null)
            _Info(
              icon: Icons.notes_outlined,
              label: 'treasury_common.notes'.tr(),
              value: notes,
            ),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16.sp, color: AppColors.textHint),
        SizedBox(width: 8.w),
        Text(label, style: AppTextTheme.caption),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.body2.copyWith(
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
          ),
        ),
      ],
    );
  }
}
