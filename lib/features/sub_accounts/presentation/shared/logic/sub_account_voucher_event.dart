import 'package:equatable/equatable.dart';

import '../../../models/sub_account_voucher_model.dart';

/// سند جديد على [subAccountId]، أو تعديل [voucherId].
class SaveSubAccountVoucherEvent extends Equatable {
  final int subAccountId;
  final int? voucherId;
  final SubAccountVoucherRequest request;

  const SaveSubAccountVoucherEvent(
    this.subAccountId,
    this.request, {
    this.voucherId,
  });

  @override
  List<Object?> get props => [subAccountId, voucherId, request];
}
