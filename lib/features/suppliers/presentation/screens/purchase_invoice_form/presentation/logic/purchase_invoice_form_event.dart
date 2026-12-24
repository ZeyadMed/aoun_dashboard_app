import 'package:equatable/equatable.dart';

import '../../../../../models/purchase_invoice_request.dart';

/// حفظ الفاتورة: إنشاء ([invoiceId] = `null`) أو تعديل.
class SubmitPurchaseInvoiceEvent extends Equatable {
  final int? invoiceId;
  final PurchaseInvoiceRequest request;

  const SubmitPurchaseInvoiceEvent(this.request, {this.invoiceId});

  @override
  List<Object?> get props => [invoiceId, request];
}
