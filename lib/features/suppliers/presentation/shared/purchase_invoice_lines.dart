import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/helpers/helpers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../models/purchase_invoice_model.dart';

/// سطر في الفاتورة: الاسم، و"الكمية × السعر"، والخصم، وإجمالي السطر.
class PurchaseInvoiceLineTile extends StatelessWidget {
  const PurchaseInvoiceLineTile({super.key, required this.line});

  final PurchaseInvoiceLine line;

  @override
  Widget build(BuildContext context) {
    final notes = line.notes;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                line.productName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 2.h),
              Text(
                'purchase_invoices.qty_x_price'.tr(
                  namedArgs: {
                    'qty': AppFormat.number(line.quantity),
                    'price': AppFormat.money(line.unitPrice),
                  },
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.caption,
              ),
              if (line.discountAmount > 0)
                Text(
                  'purchase_invoices.line_discount'.tr(
                    namedArgs: {'amount': AppFormat.money(line.discountAmount)},
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.caption.copyWith(color: AppColors.error),
                ),
              if (notes != null)
                Text(
                  notes,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                ),
            ],
          ),
        ),
        SizedBox(width: 8.w),
        Text(
          AppFormat.money(line.lineTotal),
          style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

/// جدول الإجماليات: قبل الخصم، والخصم، والضريبة، والإجمالي، ولو موجودين
/// المدفوع والمتبقي.
class PurchaseInvoiceTotalsTable extends StatelessWidget {
  const PurchaseInvoiceTotalsTable({
    super.key,
    required this.subtotal,
    required this.discountAmount,
    required this.taxAmount,
    required this.totalAmount,
    this.taxRatePercent,
    this.paidAmount,
    this.remainingAmount,
  });

  final num subtotal;
  final num discountAmount;
  final num taxAmount;
  final num totalAmount;
  final num? taxRatePercent;
  final num? paidAmount;
  final num? remainingAmount;

  @override
  Widget build(BuildContext context) {
    final rate = taxRatePercent;
    final paid = paidAmount;
    final remaining = remainingAmount;

    return Column(
      spacing: 6.h,
      children: [
        _row('purchase_invoices.subtotal'.tr(), AppFormat.money(subtotal)),
        if (discountAmount > 0)
          _row(
            'purchase_invoices.discount'.tr(),
            '- ${AppFormat.money(discountAmount)}',
            color: AppColors.error,
          ),
        if (taxAmount > 0)
          _row(
            rate == null || rate <= 0
                ? 'purchase_invoices.tax'.tr()
                : 'purchase_invoices.tax_rate'.tr(
                    namedArgs: {'rate': AppFormat.percent(rate)},
                  ),
            '+ ${AppFormat.money(taxAmount)}',
          ),
        const Divider(height: 1),
        _row(
          'purchase_invoices.total'.tr(),
          AppFormat.money(totalAmount),
          bold: true,
        ),
        if (paid != null)
          _row(
            'purchase_invoices.paid'.tr(),
            AppFormat.money(paid),
            color: AppColors.success,
          ),
        if (remaining != null)
          _row(
            'purchase_invoices.remaining'.tr(),
            AppFormat.money(remaining),
            color: remaining > 0 ? AppColors.error : AppColors.success,
            bold: true,
          ),
      ],
    );
  }

  Widget _row(String label, String value, {Color? color, bool bold = false}) {
    final style = (bold ? AppTextTheme.body1 : AppTextTheme.body2).copyWith(
      color: color,
      fontWeight: bold ? FontWeight.bold : null,
    );
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: bold ? FontWeight.bold : null,
            ),
          ),
        ),
        Text(value, style: style),
      ],
    );
  }
}
