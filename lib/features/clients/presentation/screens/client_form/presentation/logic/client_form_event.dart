import 'package:equatable/equatable.dart';

import '../../data/client_form_model_request.dart';

/// بتحفظ الفورم: إضافة لو [clientId] = `null`، وتعديل غير كده.
class SubmitClientFormEvent extends Equatable {
  final ClientFormRequest request;
  final int? clientId;

  const SubmitClientFormEvent(this.request, {this.clientId});

  bool get isEdit => clientId != null;

  @override
  List<Object?> get props => [request, clientId];
}
