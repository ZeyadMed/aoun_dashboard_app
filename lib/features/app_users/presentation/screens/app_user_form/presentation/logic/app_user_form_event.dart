import 'package:equatable/equatable.dart';

import '../../../../../models/app_user_model.dart';

/// بتحفظ الفورم: إضافة لو [userId] = `null`، وتعديل غير كده.
class SubmitAppUserFormEvent extends Equatable {
  final AppUserFormRequest request;
  final String? userId;

  const SubmitAppUserFormEvent(this.request, {this.userId});

  bool get isEdit => userId != null;

  @override
  List<Object?> get props => [request, userId];
}
