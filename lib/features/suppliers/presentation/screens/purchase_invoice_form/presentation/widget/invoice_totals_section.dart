import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../shared/purchase_invoice_lines.dart';
import 'purchase_invoice_form_controller.dart';

/// نسبة الضريبة + جدول الإجماليات (بيتحسب لايف).
class InvoiceTotalsSection extends StatelessWidget {
  const InvoiceTotalsSection({super.key, required this.controller});

  final PurchaseInvoiceFormController controller;

  static String? _validateRate(String? text) {
    final value = AppFormat.parseNumber(text);
    if (value == null) return null;
    if (value < 0 || value > 100) return 'purchase_invoices.tax_invalid'.tr();
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return AppFormSection(
      title: 'purchase_invoices.totals'.tr(),
      icon: Icons.calculate_outlined,
      children: [
        AppFormField(
          label: 'purchase_invoices.tax_percent',
          controller: controller.taxRate,
          validator: _validateRate,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: AppInputFormatters.decimal(),
          prefixIcon: Icons.percent,
        ),
        ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final totals = controller.totals;
            return PurchaseInvoiceTotalsTable(
              subtotal: totals.subtotal,
              discountAmount: totals.discountAmount,
              taxAmount: totals.taxAmount,
              totalAmount: totals.totalAmount,
              taxRatePercent: controller.taxRatePercent,
            );
          },
        ),
      ],
    );
  }
}
