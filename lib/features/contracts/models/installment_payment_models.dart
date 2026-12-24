import 'package:equatable/equatable.dart';

import '../../../core/helpers/helpers.dart';
import 'contract_details_model.dart';

/// ─────────────────────────────────────────────────────────────
/// `POST /api/installments/pay` و`PUT /api/installments/payments/{id}`
///
/// الدفعة بتتسجّل على **العقد** مش على قسط، والسيرفر بيوزّعها على
/// الأقساط بالترتيب (بيكمّل أقدم قسط مش مدفوع، وبعدين اللي بعده).
/// ─────────────────────────────────────────────────────────────
class PaymentRequest extends Equatable {
  final int contractId;

  /// > 0، ومينفعش يكون أكبر من الباقي على العقد.
  final num amount;

  /// من `treasuries/lookup` — خزن الأرباح مرفوضة.
  final int treasuryId;

  /// التحصيل: `null` = دلوقتي. التعديل: `null` = التاريخ يفضل زي ما هو.
  final DateTime? paymentDate;

  /// نص حر (كاش، تحويل...) بيتكتب في ملاحظات السند — للتحصيل بس.
  final String? paymentMethod;
  final String? notes;

  const PaymentRequest({
    required this.contractId,
    required this.amount,
    required this.treasuryId,
    this.paymentDate,
    this.paymentMethod,
    this.notes,
  });

  /// جسم `POST /pay`.
  Map<String, dynamic> toPayJson() => {
        'contractId': contractId,
        'amount': AppFormat.round2(amount),
        'treasuryId': treasuryId,
        'paymentDate': ?_date,
        'paymentMethod': ?paymentMethod,
        'notes': ?notes,
      };

  /// جسم `PUT /payments/{voucherId}` — `paymentDate: null` بيتبعت صريح
  /// عشان معناه "سيب التاريخ زي ما هو".
  Map<String, dynamic> toUpdateJson() => {
        'amount': AppFormat.round2(amount),
        'treasuryId': treasuryId,
        'paymentDate': _date,
        'notes': notes,
      };

  String? get _date {
    final date = paymentDate;
    return date == null ? null : AppFormat.apiTimestamp(date);
  }

  @override
  List<Object?> get props =>
      [contractId, amount, treasuryId, paymentDate, paymentMethod, notes];
}

/// رد التحصيل أو التعديل: سند القبض والأقساط اللي الدفعة غطّتها.
class PaymentResult extends Equatable {
  final int voucherId;
  final String voucherNumber;
  final num amount;
  final DateTime? date;
  final int? treasuryId;

  /// `{ installmentId, sequence, amount }` — نفس شكل
  /// `payments[].installments` في تفاصيل العقد.
  final List<PaymentCoverage> allocations;

  const PaymentResult({
    required this.voucherId,
    this.voucherNumber = '',
    this.amount = 0,
    this.date,
    this.treasuryId,
    this.allocations = const [],
  });

  factory PaymentResult.fromJson(Map<String, dynamic> json) => PaymentResult(
        voucherId: AppJson.toInt(json['voucherId']) ?? 0,
        voucherNumber: AppJson.string(json['voucherNumber']) ?? '',
        amount: AppJson.toNum(json['amount']) ?? 0,
        date: AppFormat.parseDate(json['date']),
        treasuryId: AppJson.toInt(json['treasuryId']),
        allocations:
            AppJson.list(json['allocations'], PaymentCoverage.fromJson),
      );

  @override
  List<Object?> get props =>
      [voucherId, voucherNumber, amount, date, treasuryId, allocations];
}
