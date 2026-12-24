import 'package:equatable/equatable.dart';

import '../../../core/helpers/helpers.dart';

/// تحويل بين خزنتين — بيعمل `TransferOut` من المصدر و`TransferIn` للهدف.
class TreasuryTransfer extends Equatable {
  final int id;
  final int fromTreasuryId;
  final String fromTreasuryName;
  final int toTreasuryId;
  final String toTreasuryName;
  final num amount;

  /// `"yyyy-MM-dd"`.
  final DateTime? transferDate;
  final String? notes;
  final DateTime? createdAt;

  const TreasuryTransfer({
    required this.id,
    this.fromTreasuryId = 0,
    this.fromTreasuryName = '',
    this.toTreasuryId = 0,
    this.toTreasuryName = '',
    this.amount = 0,
    this.transferDate,
    this.notes,
    this.createdAt,
  });

  factory TreasuryTransfer.fromJson(Map<String, dynamic> json) =>
      TreasuryTransfer(
        id: AppJson.toInt(json['id']) ?? 0,
        fromTreasuryId: AppJson.toInt(json['fromTreasuryId']) ?? 0,
        fromTreasuryName: AppJson.string(json['fromTreasuryName']) ?? '',
        toTreasuryId: AppJson.toInt(json['toTreasuryId']) ?? 0,
        toTreasuryName: AppJson.string(json['toTreasuryName']) ?? '',
        amount: AppJson.toNum(json['amount']) ?? 0,
        transferDate: AppFormat.parseDate(json['transferDate']),
        notes: AppJson.string(json['notes']),
        createdAt: AppFormat.parseDate(json['createdAt']),
      );

  @override
  List<Object?> get props => [
    id,
    fromTreasuryId,
    fromTreasuryName,
    toTreasuryId,
    toTreasuryName,
    amount,
    transferDate,
    notes,
    createdAt,
  ];
}

/// Body إضافة تحويل أو تعديله.
class TreasuryTransferRequest extends Equatable {
  final int fromTreasuryId;
  final int toTreasuryId;
  final num amount;

  /// في الإضافة: `null` = النهارده. في التعديل: `null` = التاريخ القديم.
  final DateTime? transferDate;

  /// بتتستبدل في التعديل، فبتتبعت دايماً.
  final String notes;

  const TreasuryTransferRequest({
    required this.fromTreasuryId,
    required this.toTreasuryId,
    required this.amount,
    required this.notes,
    this.transferDate,
  });

  Map<String, dynamic> toJson() => {
    'fromTreasuryId': fromTreasuryId,
    'toTreasuryId': toTreasuryId,
    'amount': amount,
    'transferDate': transferDate == null
        ? null
        : AppFormat.apiDate(transferDate!),
    'notes': notes.trim(),
  };

  @override
  List<Object?> get props => [
    fromTreasuryId,
    toTreasuryId,
    amount,
    transferDate,
    notes,
  ];
}

/// فلاتر ليستة التحويلات. الفترة على `transferDate`.
class TransfersFilter extends Equatable {
  final int? fromTreasuryId;
  final int? toTreasuryId;
  final DateTime? from;
  final DateTime? to;

  const TransfersFilter({
    this.fromTreasuryId,
    this.toTreasuryId,
    this.from,
    this.to,
  });

  bool get isEmpty =>
      fromTreasuryId == null &&
      toTreasuryId == null &&
      from == null &&
      to == null;

  Map<String, dynamic> toQuery() => {
    if (fromTreasuryId != null) 'fromTreasuryId': fromTreasuryId,
    if (toTreasuryId != null) 'toTreasuryId': toTreasuryId,
    if (from != null) 'from': AppFormat.apiDate(from!),
    if (to != null) 'to': AppFormat.apiDate(to!),
  };

  @override
  List<Object?> get props => [fromTreasuryId, toTreasuryId, from, to];
}
