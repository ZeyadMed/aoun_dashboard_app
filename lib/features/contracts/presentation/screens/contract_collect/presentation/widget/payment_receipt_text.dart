import 'package:easy_localization/easy_localization.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../data/contract_collect_model_request.dart';

/// رسالة إيصال الواتساب:
/// "تم استلام {amount} ج.م من {clientName} – عقد #{id} – سند {voucherNumber}
/// – المتبقي: {X}".
abstract final class PaymentReceiptText {
  const PaymentReceiptText._();

  static String build(PaymentReceipt receipt) => 'installments.receipt_message'
      .tr(
        namedArgs: {
          'amount': AppFormat.money(receipt.amount),
          'client': receipt.draft.client.fullName,
          'id': '${receipt.contractId}',
          'voucher': receipt.voucherNumber,
          'remaining': AppFormat.money(receipt.draft.remainingAfter),
        },
      );
}
