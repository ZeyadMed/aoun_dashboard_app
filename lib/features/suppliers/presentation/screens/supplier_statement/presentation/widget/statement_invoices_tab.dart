import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/purchase_invoice_model.dart';
import '../../../../../models/supplier_statement_model.dart';
import '../../../../shared/purchase_invoice_badges.dart';
import '../../../../shared/purchase_invoice_lines.dart';

/// الفواتير (من الأقدم للأحدث): كل فاتورة `ExpansionTile`، ولما تتفتح
/// بتعرض الأسطر والإجماليات وزرار "فتح الفاتورة".
class StatementInvoicesTab extends StatelessWidget {
  const StatementInvoicesTab({super.key, required this.invoices});

  final List<StatementInvoice> invoices;

  @override
  Widget build(BuildContext context) {
    if (invoices.isEmpty) {
      return SliverToBoxAdapter(
        child: AppEmptyView(
          title: 'suppliers.no_invoices'.tr(),
          subtitle: 'suppliers.no_invoices_sub'.tr(),
          icon: Icons.receipt_long_outlined,
        ),
      );
    }

    return SliverList.separated(
      itemCount: invoices.length,
      separatorBuilder: (_, _) => SizedBox(height: 10.h),
      itemBuilder: (context, index) => _InvoiceTile(invoice: invoices[index]),
    );
  }
}

class _InvoiceTile extends StatelessWidget {
  const _InvoiceTile({required this.invoice});

  final StatementInvoice invoice;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14.r),
      side: const BorderSide(color: AppColors.border),
    );

    return Opacity(
      opacity: invoice.status == PurchaseInvoiceStatus.draft ? 0.7 : 1,
      child: ExpansionTile(
        shape: shape,
        collapsedShape: shape,
        backgroundColor: AppColors.bgSecondary,
        collapsedBackgroundColor: AppColors.bgSecondary,
        tilePadding: EdgeInsets.symmetric(horizontal: 12.w),
        childrenPadding: EdgeInsetsDirectional.fromSTEB(12.w, 0, 12.w, 12.h),
        title: Row(
          children: [
            Flexible(
              child: Text(
                invoice.invoiceNumber,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            SizedBox(width: 6.w),
            PurchaseInvoiceStatusChip(status: invoice.status),
          ],
        ),
        subtitle: Text(
          '${AppFormat.date(invoice.invoiceDate)} · ${AppFormat.money(invoice.totalAmount)}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.caption,
        ),
        trailing: Text(
          AppFormat.money(invoice.remainingAmount),
          style: AppTextTheme.body2.copyWith(
            fontWeight: FontWeight.bold,
            color: invoice.remainingAmount > 0
                ? AppColors.error
                : AppColors.success,
          ),
        ),
        children: [
          const Divider(height: 1),
          SizedBox(height: 10.h),
          for (final line in invoice.items) ...[
            PurchaseInvoiceLineTile(line: line),
            SizedBox(height: 8.h),
          ],
          const Divider(height: 1),
          SizedBox(height: 8.h),
          PurchaseInvoiceTotalsTable(
            subtotal: invoice.subtotal,
            discountAmount: invoice.discountAmount,
            taxAmount: invoice.taxAmount,
            totalAmount: invoice.totalAmount,
            paidAmount: invoice.paidAmount,
            remainingAmount: invoice.remainingAmount,
          ),
          SizedBox(height: 10.h),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton.icon(
              onPressed: () =>
                  context.push(AppRouter.purchaseInvoiceDetailsPath(invoice.id)),
              icon: Icon(Icons.open_in_new, size: 16.sp),
              label: Text(
                'suppliers.open_invoice'.tr(),
                style: AppTextTheme.caption.copyWith(
                  color: AppColors.mainAppColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
