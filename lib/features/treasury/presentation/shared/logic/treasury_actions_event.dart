import 'package:equatable/equatable.dart';

import '../../../models/finance_entry_model.dart';
import '../../../models/treasury_change.dart';
import '../../../models/treasury_model.dart';
import '../../../models/treasury_operation_model.dart';
import '../../../models/treasury_transfer_model.dart';
import '../../../models/voucher_model.dart';

/// عملية في موديول الخزن. [TreasuryActionsBloc] بيحوّلها للـ data source
/// المناسب، وبعد النجاح بيبلّغ `TreasuryChangeNotifier` بـ [change].
sealed class TreasuryAction extends Equatable {
  const TreasuryAction();

  TreasuryChange get change;

  bool get isDelete => false;

  /// مفتاح ترجمة لرسالة النجاح لو السيرفر مرجّعش `message`.
  String get successKey;

  @override
  List<Object?> get props => [];
}

// ─── الخزن ─────────────────────────────────────────────────────

class CreateTreasuryAction extends TreasuryAction {
  final TreasuryFormRequest request;
  const CreateTreasuryAction(this.request);

  @override
  TreasuryChange get change => TreasuryChange.treasury;
  @override
  String get successKey => 'treasury_actions.treasury_created';
  @override
  List<Object?> get props => [request];
}

class UpdateTreasuryAction extends TreasuryAction {
  final int id;
  final TreasuryFormRequest request;
  const UpdateTreasuryAction(this.id, this.request);

  @override
  TreasuryChange get change => TreasuryChange.treasury;
  @override
  String get successKey => 'treasury_actions.treasury_updated';
  @override
  List<Object?> get props => [id, request];
}

class DeleteTreasuryAction extends TreasuryAction {
  final int id;
  const DeleteTreasuryAction(this.id);

  @override
  TreasuryChange get change => TreasuryChange.treasury;
  @override
  bool get isDelete => true;
  @override
  String get successKey => 'treasury_actions.treasury_deleted';
  @override
  List<Object?> get props => [id];
}

// ─── الحركات ───────────────────────────────────────────────────

class UpdateOperationAction extends TreasuryAction {
  final int id;
  final TreasuryOperationUpdateRequest request;
  const UpdateOperationAction(this.id, this.request);

  @override
  TreasuryChange get change => TreasuryChange.operation;
  @override
  String get successKey => 'treasury_actions.operation_updated';
  @override
  List<Object?> get props => [id, request];
}

class DeleteOperationAction extends TreasuryAction {
  final int id;
  const DeleteOperationAction(this.id);

  @override
  TreasuryChange get change => TreasuryChange.operation;
  @override
  bool get isDelete => true;
  @override
  String get successKey => 'treasury_actions.operation_deleted';
  @override
  List<Object?> get props => [id];
}

// ─── التحويلات ─────────────────────────────────────────────────

class CreateTransferAction extends TreasuryAction {
  final TreasuryTransferRequest request;
  const CreateTransferAction(this.request);

  @override
  TreasuryChange get change => TreasuryChange.transfer;
  @override
  String get successKey => 'treasury_actions.transfer_created';
  @override
  List<Object?> get props => [request];
}

class UpdateTransferAction extends TreasuryAction {
  final int id;
  final TreasuryTransferRequest request;
  const UpdateTransferAction(this.id, this.request);

  @override
  TreasuryChange get change => TreasuryChange.transfer;
  @override
  String get successKey => 'treasury_actions.transfer_updated';
  @override
  List<Object?> get props => [id, request];
}

class DeleteTransferAction extends TreasuryAction {
  final int id;
  const DeleteTransferAction(this.id);

  @override
  TreasuryChange get change => TreasuryChange.transfer;
  @override
  bool get isDelete => true;
  @override
  String get successKey => 'treasury_actions.transfer_deleted';
  @override
  List<Object?> get props => [id];
}

// ─── السندات ───────────────────────────────────────────────────

class CreateVoucherAction extends TreasuryAction {
  final VoucherCreateRequest request;
  const CreateVoucherAction(this.request);

  @override
  TreasuryChange get change => TreasuryChange.voucher;
  @override
  String get successKey => 'treasury_actions.voucher_created';
  @override
  List<Object?> get props => [request];
}

class UpdateVoucherAction extends TreasuryAction {
  final int id;
  final VoucherUpdateRequest request;
  const UpdateVoucherAction(this.id, this.request);

  @override
  TreasuryChange get change => TreasuryChange.voucher;
  @override
  String get successKey => 'treasury_actions.voucher_updated';
  @override
  List<Object?> get props => [id, request];
}

class DeleteVoucherAction extends TreasuryAction {
  final int id;
  const DeleteVoucherAction(this.id);

  @override
  TreasuryChange get change => TreasuryChange.voucher;
  @override
  bool get isDelete => true;
  @override
  String get successKey => 'treasury_actions.voucher_deleted';
  @override
  List<Object?> get props => [id];
}

// ─── المصروفات والإيرادات ──────────────────────────────────────

class CreateFinanceEntryAction extends TreasuryAction {
  final FinanceKind kind;
  final FinanceEntryRequest request;
  const CreateFinanceEntryAction(this.kind, this.request);

  @override
  TreasuryChange get change =>
      kind.isExpense ? TreasuryChange.expense : TreasuryChange.revenue;
  @override
  String get successKey => 'treasury_actions.${kind.name}_created';
  @override
  List<Object?> get props => [kind, request];
}

class UpdateFinanceEntryAction extends TreasuryAction {
  final FinanceKind kind;
  final int id;
  final FinanceEntryRequest request;
  const UpdateFinanceEntryAction(this.kind, this.id, this.request);

  @override
  TreasuryChange get change =>
      kind.isExpense ? TreasuryChange.expense : TreasuryChange.revenue;
  @override
  String get successKey => 'treasury_actions.${kind.name}_updated';
  @override
  List<Object?> get props => [kind, id, request];
}

class DeleteFinanceEntryAction extends TreasuryAction {
  final FinanceKind kind;
  final int id;
  const DeleteFinanceEntryAction(this.kind, this.id);

  @override
  TreasuryChange get change =>
      kind.isExpense ? TreasuryChange.expense : TreasuryChange.revenue;
  @override
  bool get isDelete => true;
  @override
  String get successKey => 'treasury_actions.${kind.name}_deleted';
  @override
  List<Object?> get props => [kind, id];
}

/// الحدث الوحيد في [TreasuryActionsBloc].
class RunTreasuryActionEvent extends Equatable {
  final TreasuryAction action;

  const RunTreasuryActionEvent(this.action);

  @override
  List<Object?> get props => [action];
}
