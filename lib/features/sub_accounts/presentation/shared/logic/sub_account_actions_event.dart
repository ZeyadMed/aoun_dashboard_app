import 'package:equatable/equatable.dart';

/// أكشنز الحذف في الموديول.
enum SubAccountAction { deleteAccount, deleteVoucher, deleteTransfer }

sealed class SubAccountActionsEvent extends Equatable {
  final int id;

  const SubAccountActionsEvent(this.id);

  SubAccountAction get action;

  @override
  List<Object?> get props => [id];
}

/// 400 لو الرصيد مش صفر أو عليه سندات أو تحويلات.
class DeleteSubAccountEvent extends SubAccountActionsEvent {
  const DeleteSubAccountEvent(super.id);

  @override
  SubAccountAction get action => SubAccountAction.deleteAccount;
}

/// [id] = id السند. 400 لو سند تحويل.
class DeleteSubAccountVoucherEvent extends SubAccountActionsEvent {
  const DeleteSubAccountVoucherEvent(super.id);

  @override
  SubAccountAction get action => SubAccountAction.deleteVoucher;
}

class DeleteSubAccountTransferEvent extends SubAccountActionsEvent {
  const DeleteSubAccountTransferEvent(super.id);

  @override
  SubAccountAction get action => SubAccountAction.deleteTransfer;
}
