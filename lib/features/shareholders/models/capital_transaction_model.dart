import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';

import '../../../core/helpers/helpers.dart';

/// اتجاه حركة رأس المال (`direction`).
enum CapitalDirection {
  deposit('Deposit', 'deposit'),
  withdrawal('Withdrawal', 'withdrawal'),
  capitalization('ProfitCapitalization', 'capitalization'),
  unknown('', 'unknown');

  const CapitalDirection(this.apiValue, this._key);

  final String apiValue;
  final String _key;

  String get label => 'shareholders.direction.$_key'.tr();

  static CapitalDirection fromApi(dynamic value) {
    final raw = value?.toString().toLowerCase();
    return values.firstWhere(
      (e) => e.apiValue.toLowerCase() == raw,
      orElse: () => unknown,
    );
  }
}

/// نوع العملية في الـ request.
///
/// ⚠️ لازم تتبعت [apiValue] بالظبط — السيرفر بيعتبر أي قيمة غير
/// `"Receipt"` سحب.
enum CapitalMovementType {
  receipt('Receipt'),
  payment('Payment');

  const CapitalMovementType(this.apiValue);

  final String apiValue;

  bool get isDeposit => this == receipt;

  static CapitalMovementType fromApi(dynamic value) =>
      value?.toString() == receipt.apiValue ? receipt : payment;
}

/// حركة رأس مال مساهم — عنصر `capital-transactions` ورد الإيداع/السحب
/// والرسملة، ورد إيداع/سحب رصيد الشركة.
///
/// [companyPercentage] و[companyShare] و[shareholderShare] بيرجعوا بقيم
/// بس في رد الرسملة، وفي الليستة دايماً 0 (متتعرضش).
class CapitalTransaction extends Equatable {
  /// بيرجع 0 في رد الرسملة لو نسبة الشركة 100%.
  final int id;
  final String voucherNumber;
  final CapitalMovementType type;
  final CapitalDirection direction;

  /// في الرسملة: نصيب المساهم الصافي.
  final num amount;

  /// رأس المال (أو رصيد الشركة) بعد الحركة.
  final num balanceAfter;
  final DateTime? date;
  final int? treasuryId;
  final String treasuryName;
  final int? classificationId;
  final String? classificationName;
  final String? notes;
  final String? userName;
  final num companyPercentage;
  final num companyShare;
  final num shareholderShare;

  const CapitalTransaction({
    required this.id,
    this.voucherNumber = '',
    this.type = CapitalMovementType.receipt,
    this.direction = CapitalDirection.unknown,
    this.amount = 0,
    this.balanceAfter = 0,
    this.date,
    this.treasuryId,
    this.treasuryName = '',
    this.classificationId,
    this.classificationName,
    this.notes,
    this.userName,
    this.companyPercentage = 0,
    this.companyShare = 0,
    this.shareholderShare = 0,
  });

  factory CapitalTransaction.fromJson(Map<String, dynamic> json) {
    final type = CapitalMovementType.fromApi(json['type']);
    var direction = CapitalDirection.fromApi(json['direction']);
    if (direction == CapitalDirection.unknown) {
      direction = type.isDeposit
          ? CapitalDirection.deposit
          : CapitalDirection.withdrawal;
    }
    return CapitalTransaction(
      id: AppJson.toInt(json['id']) ?? 0,
      voucherNumber: AppJson.string(json['voucherNumber']) ?? '',
      type: type,
      direction: direction,
      amount: AppJson.toNum(json['amount']) ?? 0,
      balanceAfter: AppJson.toNum(json['balanceAfter']) ?? 0,
      date: AppFormat.parseDate(json['date']),
      treasuryId: AppJson.toInt(json['treasuryId']),
      treasuryName: AppJson.string(json['treasuryName']) ?? '',
      classificationId: AppJson.toInt(json['capitalClassificationId']),
      classificationName: AppJson.string(json['capitalClassificationName']),
      notes: AppJson.string(json['notes']),
      userName: AppJson.string(json['userName']),
      companyPercentage: AppJson.toNum(json['companyPercentage']) ?? 0,
      companyShare: AppJson.toNum(json['companyShare']) ?? 0,
      shareholderShare: AppJson.toNum(json['shareholderShare']) ?? 0,
    );
  }

  /// التعديل والحذف للإيداع والسحب بس، مش للرسملة.
  bool get isEditable =>
      direction == CapitalDirection.deposit ||
      direction == CapitalDirection.withdrawal;

  /// المبلغ بالإشارة: السحب بالسالب.
  num get signedAmount =>
      direction == CapitalDirection.withdrawal ? -amount : amount;

  @override
  List<Object?> get props => [
    id,
    voucherNumber,
    type,
    direction,
    amount,
    balanceAfter,
    date,
    treasuryId,
    treasuryName,
    classificationId,
    classificationName,
    notes,
    userName,
    companyPercentage,
    companyShare,
    shareholderShare,
  ];
}

/// Body إيداع/سحب رأس مال مساهم، أو إيداع/سحب على رصيد الشركة (نفس
/// الشكل).
///
/// - [date] `null` في التعديل = التاريخ القديم بيفضل.
/// - [treasuryId] مطلوب في الإضافة، واختياري في تعديل حركة الشركة.
class CapitalMovementRequest extends Equatable {
  final CapitalMovementType type;
  final num amount;
  final int? treasuryId;
  final DateTime? date;
  final String notes;
  final int? classificationId;

  const CapitalMovementRequest({
    required this.type,
    required this.amount,
    this.treasuryId,
    this.date,
    this.notes = '',
    this.classificationId,
  });

  Map<String, dynamic> toJson() {
    final notes = this.notes.trim();
    final date = this.date;
    return {
      'type': type.apiValue,
      'amount': amount,
      'treasuryId': treasuryId,
      if (date != null) 'date': AppFormat.apiDate(date),
      'notes': notes.isEmpty ? null : notes,
      'capitalClassificationId': classificationId,
    };
  }

  @override
  List<Object?> get props => [
    type,
    amount,
    treasuryId,
    date,
    notes,
    classificationId,
  ];
}

/// Body رسملة ربح مساهم واحد.
///
/// [amount] أكبر من 0 ومش أكبر من `accruedProfit` (ينفع جزء بس).
class CapitalizeProfitRequest extends Equatable {
  final num amount;
  final DateTime date;
  final String notes;

  const CapitalizeProfitRequest({
    required this.amount,
    required this.date,
    this.notes = '',
  });

  Map<String, dynamic> toJson() {
    final notes = this.notes.trim();
    return {
      // السيرفر مش بيستخدمه.
      'profitsTreasuryId': 0,
      'amount': amount,
      'date': AppFormat.apiDate(date),
      'notes': notes.isEmpty ? null : notes,
    };
  }

  @override
  List<Object?> get props => [amount, date, notes];
}
