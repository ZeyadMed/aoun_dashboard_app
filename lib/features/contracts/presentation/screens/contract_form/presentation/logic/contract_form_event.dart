import 'package:equatable/equatable.dart';

import '../../data/contract_form_model_request.dart';

/// حفظ فورم العقد — [contractId] = `null` إنشاء، وغير كده تعديل.
class SubmitContractFormEvent extends Equatable {
  final ContractFormRequest request;
  final int? contractId;

  const SubmitContractFormEvent(this.request, {this.contractId});

  bool get isEdit => contractId != null;

  @override
  List<Object?> get props => [request, contractId];
}
