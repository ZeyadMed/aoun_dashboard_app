import 'package:equatable/equatable.dart';

/// أكشنز الحذف في كشف المورد.
enum SupplierAction { deleteSupplier, deletePayment }

sealed class SupplierActionsEvent extends Equatable {
  final int supplierId;

  const SupplierActionsEvent(this.supplierId);

  SupplierAction get action;

  @override
  List<Object?> get props => [supplierId];
}

/// 400 لو عليه فواتير شراء (حتى المسودة).
class DeleteSupplierEvent extends SupplierActionsEvent {
  const DeleteSupplierEvent(super.supplierId);

  @override
  SupplierAction get action => SupplierAction.deleteSupplier;
}

/// حذف دفعة مباشرة — المبلغ بيرجع للخزنة.
class DeleteSupplierPaymentEvent extends SupplierActionsEvent {
  final int voucherId;

  const DeleteSupplierPaymentEvent(super.supplierId, {required this.voucherId});

  @override
  SupplierAction get action => SupplierAction.deletePayment;

  @override
  List<Object?> get props => [supplierId, voucherId];
}
