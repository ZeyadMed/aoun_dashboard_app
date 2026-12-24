import 'package:equatable/equatable.dart';

import '../../../models/purchase_invoice_request.dart';

/// دفعة مباشرة جديدة للمورد ([voucherId] = `null`) أو تعديل دفعة.
class SaveSupplierPaymentEvent extends Equatable {
  final int supplierId;
  final int? voucherId;
  final SupplierPaymentRequest request;

  const SaveSupplierPaymentEvent(
    this.supplierId,
    this.request, {
    this.voucherId,
  });

  @override
  List<Object?> get props => [supplierId, voucherId, request];
}
