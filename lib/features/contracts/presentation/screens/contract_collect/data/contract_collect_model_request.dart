import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';

import '../../../../models/contract_details_model.dart';
import '../../../../models/installment_payment_models.dart';

/// طرق الدفع السريعة في الفورم. السيرفر بياخد نص حر، فبنبعت الاسم
/// المترجم زي ما هو (وبيتكتب في ملاحظات السند).
enum CollectPaymentMethod {
  cash('installments.method.cash'),
  bankTransfer('installments.method.bank_transfer'),
  wallet('installments.method.wallet'),
  other('installments.method.other');

  const CollectPaymentMethod(this._key);

  final String _key;

  String get label => _key.tr();
}

/// كل اللي اتعرف عن الدفعة قبل الإرسال: الطلب نفسه، وبيانات العرض اللي
/// شاشة النجاح والإيصال محتاجينها (اسم العميل، اسم الخزنة، الباقي بعدها).
class PaymentDraft extends Equatable {
  final PaymentRequest request;

  /// موجود في التعديل بس.
  final int? voucherId;

  /// رقم السند الحالي — في التعديل بس.
  final String? voucherNumber;
  final ContractParty client;
  final String? treasuryName;

  /// الباقي على العقد بعد الدفعة دي.
  final num remainingAfter;

  const PaymentDraft({
    required this.request,
    required this.client,
    required this.remainingAfter,
    this.voucherId,
    this.voucherNumber,
    this.treasuryName,
  });

  bool get isEdit => voucherId != null;

  @override
  List<Object?> get props => [
        request,
        voucherId,
        voucherNumber,
        client,
        treasuryName,
        remainingAfter,
      ];
}

/// إيصال الدفعة بعد نجاحها — شاشة النجاح ورسالة الواتساب والـ PDF.
class PaymentReceipt extends Equatable {
  final PaymentDraft draft;
  final PaymentResult result;

  const PaymentReceipt({required this.draft, required this.result});

  int get contractId => draft.request.contractId;

  String get voucherNumber => result.voucherNumber.isNotEmpty
      ? result.voucherNumber
      : (draft.voucherNumber ?? '');

  num get amount => result.amount > 0 ? result.amount : draft.request.amount;

  DateTime get date =>
      result.date ?? draft.request.paymentDate ?? DateTime.now();

  List<PaymentCoverage> get allocations => result.allocations;

  @override
  List<Object?> get props => [draft, result];
}
