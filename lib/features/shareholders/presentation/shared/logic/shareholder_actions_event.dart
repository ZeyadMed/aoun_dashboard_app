import 'package:equatable/equatable.dart';

import '../../../models/capital_transaction_model.dart';
import '../../../models/shareholder_model.dart';
import '../../../models/statement_models.dart';

/// أكشنز المساهم ورأس ماله ورصيد الشركة (محتاجة `Shareholders.FullAccess`).
enum ShareholderAction {
  create,
  update,
  delete,
  saveCapital,
  deleteCapital,
  capitalize,
  saveCompany,
  deleteCompany,
}

sealed class ShareholderActionsEvent extends Equatable {
  const ShareholderActionsEvent();

  ShareholderAction get action;
}

class CreateShareholderEvent extends ShareholderActionsEvent {
  final ShareholderFormRequest request;

  const CreateShareholderEvent(this.request);

  @override
  ShareholderAction get action => ShareholderAction.create;

  @override
  List<Object?> get props => [request];
}

class UpdateShareholderEvent extends ShareholderActionsEvent {
  final int id;
  final ShareholderFormRequest request;

  const UpdateShareholderEvent(this.id, this.request);

  @override
  ShareholderAction get action => ShareholderAction.update;

  @override
  List<Object?> get props => [id, request];
}

class DeleteShareholderEvent extends ShareholderActionsEvent {
  final int id;

  const DeleteShareholderEvent(this.id);

  @override
  ShareholderAction get action => ShareholderAction.delete;

  @override
  List<Object?> get props => [id];
}

/// إيداع/سحب جديد، أو تعديل حركة لو [transactionId] موجود.
class SaveCapitalTransactionEvent extends ShareholderActionsEvent {
  final int shareholderId;
  final int? transactionId;
  final CapitalMovementRequest request;

  const SaveCapitalTransactionEvent(
    this.shareholderId,
    this.request, {
    this.transactionId,
  });

  @override
  ShareholderAction get action => ShareholderAction.saveCapital;

  @override
  List<Object?> get props => [shareholderId, transactionId, request];
}

class DeleteCapitalTransactionEvent extends ShareholderActionsEvent {
  final int shareholderId;
  final int transactionId;

  const DeleteCapitalTransactionEvent(this.shareholderId, this.transactionId);

  @override
  ShareholderAction get action => ShareholderAction.deleteCapital;

  @override
  List<Object?> get props => [shareholderId, transactionId];
}

class CapitalizeProfitEvent extends ShareholderActionsEvent {
  final int shareholderId;
  final CapitalizeProfitRequest request;

  const CapitalizeProfitEvent(this.shareholderId, this.request);

  @override
  ShareholderAction get action => ShareholderAction.capitalize;

  @override
  List<Object?> get props => [shareholderId, request];
}

/// إيداع/سحب على رصيد الشركة، أو تعديل حركة لو [transactionId] موجود.
class SaveCompanyTransactionEvent extends ShareholderActionsEvent {
  final CapitalMovementRequest request;
  final int? transactionId;
  final CompanyEntrySource source;

  const SaveCompanyTransactionEvent(
    this.request, {
    this.transactionId,
    this.source = CompanyEntrySource.voucher,
  });

  @override
  ShareholderAction get action => ShareholderAction.saveCompany;

  @override
  List<Object?> get props => [request, transactionId, source];
}

class DeleteCompanyTransactionEvent extends ShareholderActionsEvent {
  final int transactionId;
  final CompanyEntrySource source;

  const DeleteCompanyTransactionEvent(this.transactionId, this.source);

  @override
  ShareholderAction get action => ShareholderAction.deleteCompany;

  @override
  List<Object?> get props => [transactionId, source];
}
