import 'package:equatable/equatable.dart';

import '../../../core/enum/app_enums.dart';
import '../../../core/helpers/helpers.dart';
import '../../../core/params/params.dart';
import 'sub_account_model.dart';

/// سند حساب فرعي.
///
/// ⚠️ النوع من وجهة نظر الحساب مش الخزنة:
/// - `Receipt` = صرف للحساب: الخزنة بتقل والحساب بيزيد (+).
/// - `Payment` = توريد للخزنة: الخزنة بتزيد والحساب بيقل (−).
///
/// [treasuryId] = `null` → السند طرف في تحويل بين حسابين (مبيتعدّلش ولا
/// بيتحذف من هنا — من التحويلات بس).
class SubAccountVoucher extends Equatable {
  final int id;
  final String voucherNumber;
  final int subAccountId;
  final String subAccountName;
  final VoucherType type;

  /// دايماً موجب — الإشارة من [type].
  final num amount;

  /// رصيد الحساب بعد السند.
  final num balanceAfter;
  final DateTime? date;
  final int? treasuryId;
  final String? treasuryName;

  /// بقيمة في رد الإضافة والتعديل بس، و`null` في الليستة والكشف.
  final num? treasuryBalanceAfter;
  final String? notes;

  const SubAccountVoucher({
    required this.id,
    this.voucherNumber = '',
    this.subAccountId = 0,
    this.subAccountName = '',
    this.type = VoucherType.unknown,
    this.amount = 0,
    this.balanceAfter = 0,
    this.date,
    this.treasuryId,
    this.treasuryName,
    this.treasuryBalanceAfter,
    this.notes,
  });

  factory SubAccountVoucher.fromJson(Map<String, dynamic> json) =>
      SubAccountVoucher(
        id: AppJson.toInt(json['id']) ?? 0,
        voucherNumber: AppJson.string(json['voucherNumber']) ?? '',
        subAccountId: AppJson.toInt(json['subAccountId']) ?? 0,
        subAccountName: AppJson.string(json['subAccountName']) ?? '',
        type: VoucherType.fromApi(json['type']),
        amount: AppJson.toNum(json['amount']) ?? 0,
        balanceAfter: AppJson.toNum(json['balanceAfter']) ?? 0,
        date: AppFormat.parseDate(json['date']),
        treasuryId: AppJson.toInt(json['treasuryId']),
        treasuryName: AppJson.string(json['treasuryName']),
        treasuryBalanceAfter: AppJson.toNum(json['treasuryBalanceAfter']),
        notes: AppJson.string(json['notes']),
      );

  /// طرف في تحويل بين حسابين فرعيين.
  bool get isTransfer => treasuryId == null;

  bool get isReceipt => type.isReceipt;

  /// أثر السند على رصيد الحساب (+ للصرف، − للتوريد).
  num get signedAmount => isReceipt ? amount : -amount;

  /// رقم السند الطويل مختصر: آخر 8 حروف.
  String get shortNumber => voucherNumber.length <= 8
      ? voucherNumber
      : '…${voucherNumber.substring(voucherNumber.length - 8)}';

  @override
  List<Object?> get props => [
    id,
    voucherNumber,
    subAccountId,
    subAccountName,
    type,
    amount,
    balanceAfter,
    date,
    treasuryId,
    treasuryName,
    treasuryBalanceAfter,
    notes,
  ];
}

/// رد `GET sub-accounts/{id}/statement` — الصفحات على السندات بس.
class SubAccountStatement extends Equatable {
  final SubAccount account;
  final PaginatedResponse<SubAccountVoucher> vouchers;

  const SubAccountStatement({required this.account, required this.vouchers});

  factory SubAccountStatement.fromJson(Map<String, dynamic> json) =>
      SubAccountStatement(
        account: SubAccount.fromJson(AppJson.map(json['account']) ?? const {}),
        vouchers: PaginatedResponse<SubAccountVoucher>.fromJson(
          json['vouchers'],
          SubAccountVoucher.fromJson,
        ),
      );

  @override
  List<Object?> get props => [account, vouchers];
}

/// Body إضافة سند أو تعديله.
///
/// ⚠️ في التعديل `notes` بتحل محل القديمة، فالفورم بيبعت كل الحقول
/// بقيمها الحالية.
class SubAccountVoucherRequest extends Equatable {
  final int treasuryId;
  final VoucherType type;
  final num amount;
  final DateTime? date;
  final String notes;

  const SubAccountVoucherRequest({
    required this.treasuryId,
    required this.type,
    required this.amount,
    required this.notes,
    this.date,
  });

  Map<String, dynamic> toJson() => {
    'treasuryId': treasuryId,
    // ⚠️ دايماً نص.
    'type': type.apiValue,
    'amount': amount,
    if (date != null) 'date': AppFormat.apiDate(date!),
    'notes': notes.trim(),
  };

  @override
  List<Object?> get props => [treasuryId, type, amount, date, notes];
}

/// فلاتر "كل السندات" (البحث في اسم الحساب أو موبايله في الـ bloc).
class SubAccountVouchersFilter extends Equatable {
  /// `null` = الكل.
  final VoucherType? type;
  final int? subAccountId;

  const SubAccountVouchersFilter({this.type, this.subAccountId});

  Map<String, dynamic> toQuery() => {
    'type': ?type?.apiValue,
    'subAccountId': ?subAccountId,
  };

  @override
  List<Object?> get props => [type, subAccountId];
}
