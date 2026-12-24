import 'package:equatable/equatable.dart';

import '../../../models/commission_payout_model.dart';

/// أكشنز سندات العمولة (محتاجة `Treasury.FullAccess`).
enum CommissionAction { pay, update, delete }

sealed class CommissionPayoutActionsEvent extends Equatable {
  /// المندوب صاحب العمولة — عشان الشاشات اللي بتعرضه تتحدّث.
  final int representativeId;

  const CommissionPayoutActionsEvent(this.representativeId);

  CommissionAction get action;

  @override
  List<Object?> get props => [representativeId];
}

/// صرف عمولة.
class PayCommissionEvent extends CommissionPayoutActionsEvent {
  final CommissionPayoutRequest request;

  const PayCommissionEvent(super.representativeId, this.request);

  @override
  CommissionAction get action => CommissionAction.pay;

  @override
  List<Object?> get props => [representativeId, request];
}

/// تعديل سند. لو `date` = `null` التاريخ القديم بيفضل.
class UpdateCommissionPayoutEvent extends CommissionPayoutActionsEvent {
  final int voucherId;
  final CommissionPayoutRequest request;

  const UpdateCommissionPayoutEvent(
    super.representativeId, {
    required this.voucherId,
    required this.request,
  });

  @override
  CommissionAction get action => CommissionAction.update;

  @override
  List<Object?> get props => [representativeId, voucherId, request];
}

/// حذف سند — المبلغ بيرجع للخزنة.
class DeleteCommissionPayoutEvent extends CommissionPayoutActionsEvent {
  final int voucherId;

  const DeleteCommissionPayoutEvent(
    super.representativeId, {
    required this.voucherId,
  });

  @override
  CommissionAction get action => CommissionAction.delete;

  @override
  List<Object?> get props => [representativeId, voucherId];
}
