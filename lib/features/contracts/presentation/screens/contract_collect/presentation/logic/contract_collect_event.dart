import 'package:equatable/equatable.dart';

import '../../data/contract_collect_model_request.dart';

/// بيبعت الدفعة: تحصيل جديد، أو تعديل لو [PaymentDraft.voucherId] موجود.
class SubmitPaymentEvent extends Equatable {
  final PaymentDraft draft;

  const SubmitPaymentEvent(this.draft);

  @override
  List<Object?> get props => [draft];
}
