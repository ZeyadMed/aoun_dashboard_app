import 'package:equatable/equatable.dart';

import '../../../core/helpers/helpers.dart';

/// تحويل بين حسابين فرعيين — من غير خزنة. بيعمل سند `Payment` في المصدر
/// (`SA-TRF-OUT-`) وسند `Receipt` في الهدف (`SA-TRF-IN-`).
class SubAccountTransfer extends Equatable {
  final int id;
  final int fromSubAccountId;
  final String fromSubAccountName;
  final int toSubAccountId;
  final String toSubAccountName;
  final num amount;

  /// `"yyyy-MM-dd"`.
  final DateTime? transferDate;
  final String? notes;
  final DateTime? createdAt;

  const SubAccountTransfer({
    required this.id,
    this.fromSubAccountId = 0,
    this.fromSubAccountName = '',
    this.toSubAccountId = 0,
    this.toSubAccountName = '',
    this.amount = 0,
    this.transferDate,
    this.notes,
    this.createdAt,
  });

  factory SubAccountTransfer.fromJson(Map<String, dynamic> json) =>
      SubAccountTransfer(
        id: AppJson.toInt(json['id']) ?? 0,
        fromSubAccountId: AppJson.toInt(json['fromSubAccountId']) ?? 0,
        fromSubAccountName: AppJson.string(json['fromSubAccountName']) ?? '',
        toSubAccountId: AppJson.toInt(json['toSubAccountId']) ?? 0,
        toSubAccountName: AppJson.string(json['toSubAccountName']) ?? '',
        amount: AppJson.toNum(json['amount']) ?? 0,
        transferDate: AppFormat.parseDate(json['transferDate']),
        notes: AppJson.string(json['notes']),
        createdAt: AppFormat.parseDate(json['createdAt']),
      );

  @override
  List<Object?> get props => [
    id,
    fromSubAccountId,
    fromSubAccountName,
    toSubAccountId,
    toSubAccountName,
    amount,
    transferDate,
    notes,
    createdAt,
  ];
}

/// Body إضافة تحويل أو تعديله.
class SubAccountTransferRequest extends Equatable {
  final int fromSubAccountId;
  final int toSubAccountId;
  final num amount;

  /// في الإضافة: `null` = النهارده. في التعديل: `null` = التاريخ القديم.
  final DateTime? transferDate;

  /// ⚠️ بتحل محل القديمة في التعديل، فبتتبعت دايماً. فاضية = `null`
  /// (السيرفر بيكتب "تحويل إلى/من {الحساب}" في السندات).
  final String notes;

  const SubAccountTransferRequest({
    required this.fromSubAccountId,
    required this.toSubAccountId,
    required this.amount,
    required this.notes,
    this.transferDate,
  });

  Map<String, dynamic> toJson() => {
    'fromSubAccountId': fromSubAccountId,
    'toSubAccountId': toSubAccountId,
    'amount': amount,
    'transferDate': transferDate == null
        ? null
        : AppFormat.apiDate(transferDate!),
    'notes': notes.trim().isEmpty ? null : notes.trim(),
  };

  @override
  List<Object?> get props => [
    fromSubAccountId,
    toSubAccountId,
    amount,
    transferDate,
    notes,
  ];
}

/// فلاتر ليستة التحويلات. الفترة على `transferDate` والتاريخين محسوبين.
///
/// الأسماء للعرض على الـ Chips بس.
class SubAccountTransfersFilter extends Equatable {
  final int? fromSubAccountId;
  final String? fromSubAccountName;
  final int? toSubAccountId;
  final String? toSubAccountName;
  final DateTime? from;
  final DateTime? to;

  const SubAccountTransfersFilter({
    this.fromSubAccountId,
    this.fromSubAccountName,
    this.toSubAccountId,
    this.toSubAccountName,
    this.from,
    this.to,
  });

  bool get isEmpty =>
      fromSubAccountId == null &&
      toSubAccountId == null &&
      from == null &&
      to == null;

  bool get hasPeriod => from != null || to != null;

  SubAccountTransfersFilter copyWith({
    (int, String)? Function()? fromAccount,
    (int, String)? Function()? toAccount,
    (DateTime, DateTime)? Function()? period,
  }) {
    final f = fromAccount == null
        ? (fromSubAccountId == null
              ? null
              : (fromSubAccountId!, fromSubAccountName ?? ''))
        : fromAccount();
    final t = toAccount == null
        ? (toSubAccountId == null
              ? null
              : (toSubAccountId!, toSubAccountName ?? ''))
        : toAccount();
    final p = period == null
        ? (from == null || to == null ? null : (from!, to!))
        : period();
    return SubAccountTransfersFilter(
      fromSubAccountId: f?.$1,
      fromSubAccountName: f?.$2,
      toSubAccountId: t?.$1,
      toSubAccountName: t?.$2,
      from: p?.$1,
      to: p?.$2,
    );
  }

  Map<String, dynamic> toQuery() => {
    'fromSubAccountId': ?fromSubAccountId,
    'toSubAccountId': ?toSubAccountId,
    if (from != null) 'from': AppFormat.apiDate(from!),
    if (to != null) 'to': AppFormat.apiDate(to!),
  };

  @override
  List<Object?> get props => [
    fromSubAccountId,
    fromSubAccountName,
    toSubAccountId,
    toSubAccountName,
    from,
    to,
  ];
}
