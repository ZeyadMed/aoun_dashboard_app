import 'package:equatable/equatable.dart';

import '../../../models/sub_account_transfer_model.dart';

/// تحويل جديد ([transferId] = `null`) أو تعديل تحويل.
class SaveSubAccountTransferEvent extends Equatable {
  final int? transferId;
  final SubAccountTransferRequest request;

  const SaveSubAccountTransferEvent(this.request, {this.transferId});

  @override
  List<Object?> get props => [transferId, request];
}
