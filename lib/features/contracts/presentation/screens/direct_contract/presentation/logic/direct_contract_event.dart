import 'package:equatable/equatable.dart';

import '../../data/direct_contract_model_request.dart';

/// حفظ العقد المباشر — [contractId] = `null` إنشاء، وغير كده تعديل.
class SubmitDirectContractEvent extends Equatable {
  final DirectContractRequest request;
  final int? contractId;

  const SubmitDirectContractEvent(this.request, {this.contractId});

  bool get isEdit => contractId != null;

  @override
  List<Object?> get props => [request, contractId];
}
