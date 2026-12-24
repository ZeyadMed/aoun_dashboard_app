import 'package:equatable/equatable.dart';

import '../../../../../data/representatives_data_source.dart';

/// بتحفظ الفورم: إضافة لو [representativeId] = `null`، وتعديل غير كده.
class SubmitRepresentativeFormEvent extends Equatable {
  final RepresentativeFormRequest request;
  final int? representativeId;

  const SubmitRepresentativeFormEvent(this.request, {this.representativeId});

  bool get isEdit => representativeId != null;

  @override
  List<Object?> get props => [request, representativeId];
}
