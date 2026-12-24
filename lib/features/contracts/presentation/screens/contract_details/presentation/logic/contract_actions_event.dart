import 'package:equatable/equatable.dart';

/// أكشنز العقد اللي محتاجة `Clients.FullAccess`.
enum ContractAction { cancel, delete, deletePayment, cancelInstallmentPayments }

sealed class ContractActionsEvent extends Equatable {
  /// رقم العقد.
  final int id;

  /// العميل صاحب العقد — عشان شاشة العميل تتحدّث.
  final int? clientId;

  const ContractActionsEvent(this.id, {this.clientId});

  ContractAction get action;

  @override
  List<Object?> get props => [id, clientId];
}

/// إلغاء: البضاعة بترجع للمخزن والمقدم بيترد من الخزنة.
class CancelContractEvent extends ContractActionsEvent {
  const CancelContractEvent(super.id, {super.clientId});

  @override
  ContractAction get action => ContractAction.cancel;
}

/// حذف نهائي — للعقد الملغي بس.
class DeleteContractEvent extends ContractActionsEvent {
  const DeleteContractEvent(super.id, {super.clientId});

  @override
  ContractAction get action => ContractAction.delete;
}

/// حذف دفعة تحصيل: الفلوس بترجع من الخزنة وباقي الدفعات بيتوزع من جديد.
class DeletePaymentEvent extends ContractActionsEvent {
  /// `payments[].id`.
  final int voucherId;

  const DeletePaymentEvent(
    super.id, {
    required this.voucherId,
    super.clientId,
  });

  @override
  ContractAction get action => ContractAction.deletePayment;

  @override
  List<Object?> get props => [...super.props, voucherId];
}

/// إلغاء كل الدفعات اللي لمست قسط معيّن.
class CancelInstallmentPaymentsEvent extends ContractActionsEvent {
  final int installmentId;

  const CancelInstallmentPaymentsEvent(
    super.id, {
    required this.installmentId,
    super.clientId,
  });

  @override
  ContractAction get action => ContractAction.cancelInstallmentPayments;

  @override
  List<Object?> get props => [...super.props, installmentId];
}
