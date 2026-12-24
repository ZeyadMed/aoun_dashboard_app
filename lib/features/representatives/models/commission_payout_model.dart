import 'package:equatable/equatable.dart';

import '../../../core/helpers/helpers.dart';

/// Body صرف العمولة وتعديل سندها.
class CommissionPayoutRequest extends Equatable {
  /// أكبر من 0، ومش أكبر من العمولة المستحقة.
  final num amount;

  /// الخزنة اللي هيتخصم منها — مسموح رصيدها يبقى سالب.
  final int treasuryId;

  /// لو `null` في التعديل التاريخ القديم بيفضل.
  final DateTime? date;
  final String? notes;

  const CommissionPayoutRequest({
    required this.amount,
    required this.treasuryId,
    this.date,
    this.notes,
  });

  Map<String, dynamic> toJson() => {
        'amount': amount,
        'treasuryId': treasuryId,
        if (date != null) 'date': AppFormat.apiDate(date!),
        if (notes != null && notes!.trim().isNotEmpty) 'notes': notes!.trim(),
      };

  @override
  List<Object?> get props => [amount, treasuryId, date, notes];
}

/// رد صرف العمولة.
class CommissionPayoutResult extends Equatable {
  final int representativeId;
  final String representativeName;

  /// id سند الصرف — للتعديل أو الحذف.
  final int voucherId;
  final String voucherNumber;
  final num amountPaid;
  final String treasuryName;
  final num treasuryBalanceAfter;
  final num outstandingCommission;

  const CommissionPayoutResult({
    this.representativeId = 0,
    this.representativeName = '',
    this.voucherId = 0,
    this.voucherNumber = '',
    this.amountPaid = 0,
    this.treasuryName = '',
    this.treasuryBalanceAfter = 0,
    this.outstandingCommission = 0,
  });

  factory CommissionPayoutResult.fromJson(Map<String, dynamic> json) =>
      CommissionPayoutResult(
        representativeId: AppJson.toInt(json['representativeId']) ?? 0,
        representativeName: AppJson.string(json['representativeName']) ?? '',
        voucherId: AppJson.toInt(json['voucherId']) ?? 0,
        voucherNumber: AppJson.string(json['voucherNumber']) ?? '',
        amountPaid: AppJson.toNum(json['amountPaid']) ?? 0,
        treasuryName: AppJson.string(json['treasuryName']) ?? '',
        treasuryBalanceAfter: AppJson.toNum(json['treasuryBalanceAfter']) ?? 0,
        outstandingCommission:
            AppJson.toNum(json['outstandingCommission']) ?? 0,
      );

  @override
  List<Object?> get props => [
        representativeId,
        representativeName,
        voucherId,
        voucherNumber,
        amountPaid,
        treasuryName,
        treasuryBalanceAfter,
        outstandingCommission,
      ];
}

/// سند صرف عمولة — عنصر في `commission-payouts`.
class CommissionPayout extends Equatable {
  final int id;
  final String voucherNumber;
  final int representativeId;
  final String representativeName;
  final num amount;
  final DateTime? date;
  final int treasuryId;
  final String treasuryName;
  final String? notes;

  const CommissionPayout({
    required this.id,
    this.voucherNumber = '',
    this.representativeId = 0,
    this.representativeName = '',
    this.amount = 0,
    this.date,
    this.treasuryId = 0,
    this.treasuryName = '',
    this.notes,
  });

  factory CommissionPayout.fromJson(Map<String, dynamic> json) =>
      CommissionPayout(
        id: AppJson.toInt(json['id']) ?? 0,
        voucherNumber: AppJson.string(json['voucherNumber']) ?? '',
        representativeId: AppJson.toInt(json['representativeId']) ?? 0,
        representativeName: AppJson.string(json['representativeName']) ?? '',
        amount: AppJson.toNum(json['amount']) ?? 0,
        date: AppFormat.parseDate(json['date']),
        treasuryId: AppJson.toInt(json['treasuryId']) ?? 0,
        treasuryName: AppJson.string(json['treasuryName']) ?? '',
        notes: AppJson.string(json['notes']),
      );

  /// رقم السند مختصر للعرض: `PAY-COMM-20261222-0812` → `…-0812`.
  String get shortVoucherNumber {
    final parts = voucherNumber.split('-');
    if (voucherNumber.length <= 14 || parts.length < 2) return voucherNumber;
    return '…-${parts.last}';
  }

  @override
  List<Object?> get props => [
        id,
        voucherNumber,
        representativeId,
        representativeName,
        amount,
        date,
        treasuryId,
        treasuryName,
        notes,
      ];
}

/// طلب من مندوب — للعرض بس (مفيش endpoint للإنشاء).
class RepresentativeRequest extends Equatable {
  final int id;
  final int representativeId;
  final String representativeName;
  final String description;
  final DateTime? createdAt;

  const RepresentativeRequest({
    required this.id,
    this.representativeId = 0,
    this.representativeName = '',
    this.description = '',
    this.createdAt,
  });

  factory RepresentativeRequest.fromJson(Map<String, dynamic> json) =>
      RepresentativeRequest(
        id: AppJson.toInt(json['id']) ?? 0,
        representativeId: AppJson.toInt(json['representativeId']) ?? 0,
        representativeName: AppJson.string(json['representativeName']) ?? '',
        description: AppJson.string(json['description']) ?? '',
        createdAt: AppFormat.parseDate(json['createdAt']),
      );

  @override
  List<Object?> get props =>
      [id, representativeId, representativeName, description, createdAt];
}
