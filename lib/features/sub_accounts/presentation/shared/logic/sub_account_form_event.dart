import 'package:equatable/equatable.dart';

import '../../../models/sub_account_model.dart';

/// إضافة حساب ([subAccountId] = `null`) أو تعديله.
class SaveSubAccountEvent extends Equatable {
  final int? subAccountId;
  final SubAccountFormRequest request;

  const SaveSubAccountEvent(this.request, {this.subAccountId});

  @override
  List<Object?> get props => [subAccountId, request];
}
