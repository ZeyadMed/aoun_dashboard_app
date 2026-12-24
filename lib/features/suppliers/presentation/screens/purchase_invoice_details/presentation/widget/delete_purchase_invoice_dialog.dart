import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/purchase_invoice_model.dart';
import '../../../../shared/logic/purchase_invoice_actions_bloc.dart';

/// ديالوج تأكيد الحذف بالأثر المتوقع: "سيتم سحب الكميات من «المخزن»"
/// و"سيتم إرجاع X إلى الخزن". المسودة ملهاش أثر.
abstract final class DeletePurchaseInvoiceDialog {
  const DeletePurchaseInvoiceDialog._();

  static Future<void> show(
    BuildContext context, {
    required PurchaseInvoiceDetails invoice,
  }) async {
    final bloc = context.read<PurchaseInvoiceActionsBloc>();
    final impact = <String>[
      if (invoice.isDraft) 'purchase_invoices.delete_draft_impact'.tr(),
      if (!invoice.isDraft && !invoice.isDirect && invoice.warehouseName.isNotEmpty)
        'purchase_invoices.delete_stock_impact'.tr(
          namedArgs: {'warehouse': invoice.warehouseName},
        ),
      if (!invoice.isDraft && invoice.paidAmount > 0)
        'purchase_invoices.delete_money_impact'.tr(
          namedArgs: {'amount': AppFormat.money(invoice.paidAmount)},
        ),
    ];

    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'purchase_invoices.delete_title'.tr(
        namedArgs: {'number': invoice.invoiceNumber},
      ),
      message: [
        'purchase_invoices.delete_body'.tr(),
        for (final line in impact) '• $line',
      ].join('\n'),
      confirmLabel: 'common.delete'.tr(),
    );
    if (confirmed) bloc.add(DeletePurchaseInvoiceEvent(invoice.id));
  }
}
