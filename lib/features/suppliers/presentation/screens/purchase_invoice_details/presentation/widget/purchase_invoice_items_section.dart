import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/purchase_invoice_model.dart';
import '../../../../shared/purchase_invoice_lines.dart';

/// كارت لكل سطر، وبعدهم كارت الإجماليات.
class PurchaseInvoiceItemsSection extends StatelessWidget {
  const PurchaseInvoiceItemsSection({super.key, required this.invoice});

  final PurchaseInvoiceDetails invoice;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12.h,
      children: [
        AppFormSection(
          title: 'purchase_invoices.items_count'.tr(
            namedArgs: {'n': '${invoice.items.length}'},
          ),
          icon: Icons.inventory_2_outlined,
          children: [
            for (var i = 0; i < invoice.items.length; i++) ...[
              if (i > 0) const Divider(height: 1),
              PurchaseInvoiceLineTile(line: invoice.items[i]),
            ],
          ],
        ),
        AppFormSection(
          title: 'purchase_invoices.totals'.tr(),
          icon: Icons.calculate_outlined,
          children: [
            PurchaseInvoiceTotalsTable(
              subtotal: invoice.subtotal,
              discountAmount: invoice.discountAmount,
              taxAmount: invoice.taxAmount,
              totalAmount: invoice.totalAmount,
              taxRatePercent: invoice.taxRatePercent,
              paidAmount: invoice.paidAmount,
              remainingAmount: invoice.remainingAmount,
            ),
          ],
        ),
      ],
    );
  }
}
