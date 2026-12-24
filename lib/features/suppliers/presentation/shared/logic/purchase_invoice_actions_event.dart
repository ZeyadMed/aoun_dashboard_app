import 'package:equatable/equatable.dart';

import '../../../models/purchase_invoice_request.dart';

/// أكشنز الفاتورة من شاشة التفاصيل.
enum PurchaseInvoiceAction { confirm, pay, delete }

sealed class PurchaseInvoiceActionsEvent extends Equatable {
  final int invoiceId;

  const PurchaseInvoiceActionsEvent(this.invoiceId);

  PurchaseInvoiceAction get action;

  @override
  List<Object?> get props => [invoiceId];
}

/// تأكيد مسودة. [treasuryId] = `null` → الخزنة المحفوظة على الفاتورة.
class ConfirmPurchaseInvoiceEvent extends PurchaseInvoiceActionsEvent {
  final int? treasuryId;

  const ConfirmPurchaseInvoiceEvent(super.invoiceId, {this.treasuryId});

  @override
  PurchaseInvoiceAction get action => PurchaseInvoiceAction.confirm;

  @override
  List<Object?> get props => [invoiceId, treasuryId];
}

/// دفعة على الفاتورة — مبتتعدلش ولا بتتحذف بعد كده.
class PayPurchaseInvoiceEvent extends PurchaseInvoiceActionsEvent {
  final SupplierPaymentRequest request;

  const PayPurchaseInvoiceEvent(super.invoiceId, this.request);

  @override
  PurchaseInvoiceAction get action => PurchaseInvoiceAction.pay;

  @override
  List<Object?> get props => [invoiceId, request];
}

class DeletePurchaseInvoiceEvent extends PurchaseInvoiceActionsEvent {
  const DeletePurchaseInvoiceEvent(super.invoiceId);

  @override
  PurchaseInvoiceAction get action => PurchaseInvoiceAction.delete;
}
