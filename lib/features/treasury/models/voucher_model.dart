import 'package:equatable/equatable.dart';

import '../../../core/enum/app_enums.dart';
import '../../../core/helpers/helpers.dart';

/// سند قبض أو صرف — عنصر في `vouchers` أو `vouchers/{id}`.
///
/// كل عملية في النظام بتعمل سند تلقائي. السند اليدوي [referenceType] بتاعه
/// `Other`. تعديل/حذف أي سند بيمشي في flow العملية الأصلية.
class Voucher extends Equatable {
  final int id;
  final String voucherNumber;
  final VoucherType type;

  /// "سند قبض" / "سند صرف" من السيرفر.
  final String? typeAr;
  final num amount;

  /// `DateTime` من غير `Z` — بيتعرض التاريخ بس.
  final DateTime? date;
  final int treasuryId;
  final String treasuryName;

  /// مع `Expense`/`Revenue`: الطرف هو المندوب، أو "الإدارة" لو [partyId] = null.
  final TreasuryPartyType partyType;
  final String? partyTypeAr;
  final int? partyId;
  final String? partyName;
  final TreasuryReferenceType referenceType;
  final String? referenceTypeAr;
  final int? referenceId;
  final String? notes;

  /// سند مجمّع (ترحيل الأرباح لرأس المال) — مينفعش يتعدّل ولا يتحذف.
  final bool isGroup;
  final int? groupId;
  final List<VoucherGroupLine> groupLines;

  /// ⚠️ مش بيراعوا دور المستخدم — لازم كمان
  /// `PermissionsService.canChangeTreasuryEntry`.
  final bool canEdit;
  final bool canDelete;

  /// السبب لو [canEdit] = false ("هذا السند يُعدَّل من شاشة العقد.").
  final String? editHint;

  /// الطرف بالشكل اللي الـ PUT محتاجه (في التفاصيل).
  final String? relatedPartyType;
  final int? relatedPartyId;

  /// سندات التحصيل بس: الدفعة اتوزعت على أنهي أقساط.
  final List<InstallmentAllocation> installmentAllocations;

  const Voucher({
    required this.id,
    this.voucherNumber = '',
    this.type = VoucherType.unknown,
    this.typeAr,
    this.amount = 0,
    this.date,
    this.treasuryId = 0,
    this.treasuryName = '',
    this.partyType = TreasuryPartyType.unknown,
    this.partyTypeAr,
    this.partyId,
    this.partyName,
    this.referenceType = TreasuryReferenceType.unknown,
    this.referenceTypeAr,
    this.referenceId,
    this.notes,
    this.isGroup = false,
    this.groupId,
    this.groupLines = const [],
    this.canEdit = false,
    this.canDelete = false,
    this.editHint,
    this.relatedPartyType,
    this.relatedPartyId,
    this.installmentAllocations = const [],
  });

  factory Voucher.fromJson(Map<String, dynamic> json) => Voucher(
    id: AppJson.toInt(json['id']) ?? 0,
    voucherNumber: AppJson.string(json['voucherNumber']) ?? '',
    type: VoucherType.fromApi(json['type']),
    typeAr: AppJson.string(json['typeAr']),
    amount: AppJson.toNum(json['amount']) ?? 0,
    date: AppFormat.parseDate(json['date']),
    treasuryId: AppJson.toInt(json['treasuryId']) ?? 0,
    treasuryName: AppJson.string(json['treasuryName']) ?? '',
    partyType: TreasuryPartyType.fromApi(json['partyType']),
    partyTypeAr: AppJson.string(json['partyTypeAr']),
    partyId: AppJson.toInt(json['partyId']),
    partyName: AppJson.string(json['partyName']),
    referenceType: TreasuryReferenceType.fromApi(json['referenceType']),
    referenceTypeAr: AppJson.string(json['referenceTypeAr']),
    referenceId: AppJson.toInt(json['referenceId']),
    notes: AppJson.string(json['notes']),
    isGroup: AppJson.toBool(json['isGroup']) ?? false,
    groupId: AppJson.toInt(json['groupId']),
    groupLines: AppJson.list(json['groupLines'], VoucherGroupLine.fromJson),
    canEdit: AppJson.toBool(json['canEdit']) ?? false,
    canDelete: AppJson.toBool(json['canDelete']) ?? false,
    editHint: AppJson.string(json['editHint']),
    relatedPartyType: AppJson.string(json['relatedPartyType']),
    relatedPartyId: AppJson.toInt(json['relatedPartyId']),
    installmentAllocations: AppJson.list(
      json['installmentAllocations'],
      InstallmentAllocation.fromJson,
    ),
  );

  bool get isReceipt => type.isReceipt;

  /// سند يدوي — الطرف بيتعدّل منه.
  bool get isManual => referenceType == TreasuryReferenceType.other;

  /// رقم السند الطويل مختصر: آخر 8 حروف.
  String get shortNumber => voucherNumber.length <= 8
      ? voucherNumber
      : '…${voucherNumber.substring(voucherNumber.length - 8)}';

  /// نوع الطرف للـ PUT: [relatedPartyType] لو موجود، وإلا [partyType].
  TreasuryPartyType get editablePartyType {
    final related = TreasuryPartyType.fromApi(relatedPartyType);
    return related != TreasuryPartyType.unknown ? related : partyType;
  }

  /// id الطرف للـ PUT.
  int? get editablePartyId => relatedPartyId ?? partyId;

  @override
  List<Object?> get props => [
    id,
    voucherNumber,
    type,
    typeAr,
    amount,
    date,
    treasuryId,
    treasuryName,
    partyType,
    partyTypeAr,
    partyId,
    partyName,
    referenceType,
    referenceTypeAr,
    referenceId,
    notes,
    isGroup,
    groupId,
    groupLines,
    canEdit,
    canDelete,
    editHint,
    relatedPartyType,
    relatedPartyId,
    installmentAllocations,
  ];
}

/// سطر في سند مجمّع. الشكل مش ثابت، فبيقرا أشهر الأسماء.
class VoucherGroupLine extends Equatable {
  final int? id;
  final String name;
  final num amount;
  final String? voucherNumber;
  final String? treasuryName;

  const VoucherGroupLine({
    this.id,
    this.name = '',
    this.amount = 0,
    this.voucherNumber,
    this.treasuryName,
  });

  factory VoucherGroupLine.fromJson(Map<String, dynamic> json) =>
      VoucherGroupLine(
        id: AppJson.toInt(json['id']),
        name:
            AppJson.string(
              json['partyName'] ??
                  json['shareholderName'] ??
                  json['name'] ??
                  json['description'],
            ) ??
            '',
        amount: AppJson.toNum(json['amount']) ?? 0,
        voucherNumber: AppJson.string(json['voucherNumber']),
        treasuryName: AppJson.string(json['treasuryName']),
      );

  @override
  List<Object?> get props => [id, name, amount, voucherNumber, treasuryName];
}

/// "قسط رقم [sequence] ← [amount]".
class InstallmentAllocation extends Equatable {
  final int installmentId;
  final int sequence;
  final num amount;

  const InstallmentAllocation({
    required this.installmentId,
    this.sequence = 0,
    this.amount = 0,
  });

  factory InstallmentAllocation.fromJson(Map<String, dynamic> json) =>
      InstallmentAllocation(
        installmentId: AppJson.toInt(json['installmentId']) ?? 0,
        sequence: AppJson.toInt(json['sequence']) ?? 0,
        amount: AppJson.toNum(json['amount']) ?? 0,
      );

  @override
  List<Object?> get props => [installmentId, sequence, amount];
}

/// نتيجة بحث في `vouchers/parties`.
class VoucherParty extends Equatable {
  final TreasuryPartyType type;
  final String? typeAr;
  final int id;
  final String name;
  final String? phone;

  const VoucherParty({
    required this.type,
    required this.id,
    required this.name,
    this.typeAr,
    this.phone,
  });

  factory VoucherParty.fromJson(Map<String, dynamic> json) => VoucherParty(
    type: TreasuryPartyType.fromApi(json['type']),
    typeAr: AppJson.string(json['typeAr']),
    id: AppJson.toInt(json['id']) ?? 0,
    name: AppJson.string(json['name']) ?? '',
    phone: AppJson.string(json['phone']),
  );

  @override
  List<Object?> get props => [type, typeAr, id, name, phone];
}

/// تصنيف رأس مال (لسند المساهم، ولعمليات رأس المال في موديول المساهمين).
///
/// [notes] و[createdAt] و[transactionsCount] بيرجعوا في
/// `shareholders/capital-classifications` بس.
class CapitalClassification extends Equatable {
  final int id;
  final String name;
  final String? notes;
  final DateTime? createdAt;

  /// عدد العمليات المربوطة بيه — لو أكبر من 0 مينفعش يتحذف.
  final int transactionsCount;

  const CapitalClassification({
    required this.id,
    required this.name,
    this.notes,
    this.createdAt,
    this.transactionsCount = 0,
  });

  factory CapitalClassification.fromJson(Map<String, dynamic> json) =>
      CapitalClassification(
        id: AppJson.toInt(json['id']) ?? 0,
        name: AppJson.string(json['name']) ?? '',
        notes: AppJson.string(json['notes']),
        createdAt: AppFormat.parseDate(json['createdAt']),
        transactionsCount: AppJson.toInt(json['transactionsCount']) ?? 0,
      );

  bool get canDelete => transactionsCount == 0;

  @override
  List<Object?> get props => [id, name, notes, createdAt, transactionsCount];
}

/// فلاتر ليستة السندات.
class VouchersFilter extends Equatable {
  /// `null` = الكل.
  final VoucherType? type;
  final String search;

  /// `true` → `sortBy=date`. الافتراضي بالأحدث في الإنشاء.
  final bool sortByDate;

  const VouchersFilter({this.type, this.search = '', this.sortByDate = false});

  Map<String, dynamic> toQuery() => {
    if (type != null) 'type': type!.apiValue,
    if (search.trim().isNotEmpty) 'search': search.trim(),
    if (sortByDate) 'sortBy': 'date',
  };

  VouchersFilter copyWith({
    VoucherType? Function()? type,
    String? search,
    bool? sortByDate,
  }) => VouchersFilter(
    type: type == null ? this.type : type(),
    search: search ?? this.search,
    sortByDate: sortByDate ?? this.sortByDate,
  );

  @override
  List<Object?> get props => [type, search, sortByDate];
}

/// Body إنشاء سند يدوي (`POST vouchers`).
///
/// ⚠️ مع [TreasuryPartyType.subAccount] المعنى معكوس: `Receipt` = صرف من
/// الخزنة للحساب الفرعي، و`Payment` = الحساب الفرعي بيدفع للخزنة.
class VoucherCreateRequest extends Equatable {
  final VoucherType type;
  final num amount;
  final int treasuryId;
  final DateTime date;

  /// الافتراضي `Other`.
  final TreasuryPartyType partyType;

  /// مطلوب مع `SubAccount` و`Shareholder`.
  final int? partyId;
  final String notes;

  /// مع `Shareholder` بس.
  final int? capitalClassificationId;

  const VoucherCreateRequest({
    required this.type,
    required this.amount,
    required this.treasuryId,
    required this.date,
    this.partyType = TreasuryPartyType.other,
    this.partyId,
    this.notes = '',
    this.capitalClassificationId,
  });

  Map<String, dynamic> toJson() => {
    'type': type.apiValue,
    'amount': amount,
    'treasuryId': treasuryId,
    'date': AppFormat.apiDate(date),
    'relatedPartyType': partyType.apiValue,
    'relatedPartyId': partyType == TreasuryPartyType.other ? null : partyId,
    'notes': notes.trim(),
    'capitalClassificationId': partyType == TreasuryPartyType.shareholder
        ? capitalClassificationId
        : null,
  };

  @override
  List<Object?> get props => [
    type,
    amount,
    treasuryId,
    date,
    partyType,
    partyId,
    notes,
    capitalClassificationId,
  ];
}

/// Body تعديل سند (`PUT vouchers/{id}`).
///
/// ⚠️ الطرف بيتطبق على السند اليدوي بس، ولو مبعتهوش هيتمسح — فبيتبعت
/// دايماً بقيمته الحالية. والملاحظات كمان بتتبعت دايماً.
class VoucherUpdateRequest extends Equatable {
  final num amount;
  final int treasuryId;
  final DateTime? date;
  final TreasuryPartyType partyType;
  final int? partyId;
  final String notes;

  const VoucherUpdateRequest({
    required this.amount,
    required this.treasuryId,
    required this.notes,
    this.date,
    this.partyType = TreasuryPartyType.other,
    this.partyId,
  });

  Map<String, dynamic> toJson() => {
    'amount': amount,
    'treasuryId': treasuryId,
    'date': date == null ? null : AppFormat.apiDate(date!),
    'relatedPartyType': partyType == TreasuryPartyType.unknown
        ? TreasuryPartyType.other.apiValue
        : partyType.apiValue,
    'relatedPartyId': partyId,
    'notes': notes.trim(),
  };

  @override
  List<Object?> get props => [
    amount,
    treasuryId,
    date,
    partyType,
    partyId,
    notes,
  ];
}
