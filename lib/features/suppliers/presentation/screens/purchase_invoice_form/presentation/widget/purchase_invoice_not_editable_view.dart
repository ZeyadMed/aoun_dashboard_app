import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/purchase_invoice_model.dart';

/// الفاتورة مينفعش تتعدّل من هنا: مربوطة بعقد (بتتعدّل من شاشة العقد) أو
/// ملغية — نفس قواعد السيرفر، عشان المستخدم ميملاش فورم كامل ويترفض.
class PurchaseInvoiceNotEditableView extends StatelessWidget {
  const PurchaseInvoiceNotEditableView({super.key, required this.invoice});

  final PurchaseInvoiceDetails invoice;

  @override
  Widget build(BuildContext context) {
    final contractId = invoice.contractId;

    return AppEmptyView(
      icon: Icons.lock_outline,
      title: 'purchase_invoices.not_editable_title'.tr(),
      subtitle: contractId != null
          ? 'purchase_invoices.linked_contract'.tr(
              namedArgs: {'id': '$contractId'},
            )
          : 'purchase_invoices.not_editable_cancelled'.tr(),
      action: contractId != null
          ? FilledButton.icon(
              onPressed: () =>
                  context.pushReplacement(AppRouter.contractDetailsPath(contractId)),
              icon: const Icon(Icons.open_in_new),
              label: Text('treasury_common.open_contract'.tr()),
            )
          : null,
    );
  }
}
