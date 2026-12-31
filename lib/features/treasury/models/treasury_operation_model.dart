import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';

import '../../../core/enum/app_enums.dart';
import '../../../core/helpers/helpers.dart';

/// حركة خزنة — صف في `treasuries/operations`.
class TreasuryOperation extends Equatable {
  final int id;
  final String description;
  final num amount;

  /// موجب للقبض، وسالب للصرف.
  final num signedAmount;
  final VoucherType direction;

  /// بالتوقيت المحلي (السيرفر بيرجعها UTC وآخرها `Z`).
  final DateTime? date;
  final String? userName;

  /// الرصيد بعد الحركة (بيتحسب لحظياً).
  final num balanceAfter;
  final int treasuryId;
  final String treasuryName;

  /// `unknown` لو السيرفر مش بيرجّعه.
  final TreasuryType treasuryType;
  final TreasuryReferenceType referenceType;

  /// معناه بيتغير حسب [referenceType] — شوف [TreasuryReferenceType].
  final int? referenceId;
  final TreasuryPartyType partyType;
  final int? partyId;

  /// ممكن يبقى `null` لو الطرف اتحذف.
  final String? partyName;

  /// ⚠️ مش بيراعوا دور المستخدم — لازم كمان
  /// `PermissionsService.canChangeTreasuryEntry`.
  final bool canEdit;
  final bool canDelete;

  /// الملاحظات الحالية لو السيرفر رجّعها — لازم تتبعت تاني في التعديل.
  final String? notes;

  const TreasuryOperation({
    required this.id,
    this.description = '',
    this.amount = 0,
    this.signedAmount = 0,
    this.direction = VoucherType.unknown,
    this.date,
    this.userName,
    this.balanceAfter = 0,
    this.treasuryId = 0,
    this.treasuryName = '',
    this.treasuryType = TreasuryType.unknown,
    this.referenceType = TreasuryReferenceType.unknown,
    this.referenceId,
    this.partyType = TreasuryPartyType.unknown,
    this.partyId,
    this.partyName,
    this.canEdit = false,
    this.canDelete = false,
    this.notes,
  });

  factory TreasuryOperation.fromJson(Map<String, dynamic> json) {
    final amount = AppJson.toNum(json['amount']) ?? 0;
    final direction = VoucherType.fromApi(json['direction']);
    return TreasuryOperation(
      id: AppJson.toInt(json['id']) ?? 0,
      description: AppJson.string(json['description']) ?? '',
      amount: amount,
      signedAmount:
          AppJson.toNum(json['signedAmount']) ??
          (direction == VoucherType.payment ? -amount : amount),
      direction: direction,
      date: AppFormat.parseDate(json['date'])?.toLocal(),
      userName: AppJson.string(json['userName']),
      balanceAfter: AppJson.toNum(json['balanceAfter']) ?? 0,
      treasuryId: AppJson.toInt(json['treasuryId']) ?? 0,
      treasuryName: AppJson.string(json['treasuryName']) ?? '',
      treasuryType: TreasuryType.fromApi(json['treasuryType']),
      referenceType: TreasuryReferenceType.fromApi(json['referenceType']),
      referenceId: AppJson.toInt(json['referenceId']),
      partyType: TreasuryPartyType.fromApi(json['partyType']),
      partyId: AppJson.toInt(json['partyId']),
      partyName: AppJson.string(json['partyName']),
      canEdit: AppJson.toBool(json['canEdit']) ?? false,
      canDelete: AppJson.toBool(json['canDelete']) ?? false,
      notes: AppJson.string(json['notes']),
    );
  }

  bool get isReceipt => signedAmount >= 0;

  /// اسم الطرف للعرض: "حساب الشركة" للـ `Company`، و`null` لو مش معروف.
  String? get displayPartyName {
    if (partyName != null) return partyName;
    if (partyType == TreasuryPartyType.company) {
      return 'enums.party_type.company_account'.tr();
    }
    return null;
  }

  @override
  List<Object?> get props => [
    id,
    description,
    amount,
    signedAmount,
    direction,
    date,
    userName,
    balanceAfter,
    treasuryId,
    treasuryName,
    treasuryType,
    referenceType,
    referenceId,
    partyType,
    partyId,
    partyName,
    canEdit,
    canDelete,
    notes,
  ];
}

/// Body تعديل حركة خزنة (`PUT treasuries/operations/{id}`).
class TreasuryOperationUpdateRequest extends Equatable {
  /// أكبر من 0.
  final num amount;

  /// `null` → التاريخ بيفضل زي ما هو.
  final DateTime? date;

  /// ابعته **بس** لو المستخدم غيّر الخزنة فعلاً. في التحويل بيغيّر جانب
  /// الحركة دي بس (المصدر لـ `TransferOut`، والهدف لـ `TransferIn`).
  final int? treasuryId;

  /// ⚠️ بيتبعت دايماً — لو اتشال الملاحظات بتتمسح.
  final String notes;

  const TreasuryOperationUpdateRequest({
    required this.amount,
    required this.notes,
    this.date,
    this.treasuryId,
  });

  Map<String, dynamic> toJson() => {
    'amount': amount,
    'date': date == null ? null : AppFormat.apiDate(date!),
    'treasuryId': treasuryId,
    'notes': notes.trim(),
  };

  @override
  List<Object?> get props => [amount, date, treasuryId, notes];
}
