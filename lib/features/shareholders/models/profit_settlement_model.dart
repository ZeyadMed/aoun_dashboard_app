import 'package:equatable/equatable.dart';

import '../../../core/helpers/helpers.dart';
import '../../../core/params/params.dart';

/// سطر مساهم في معاينة التوزيع، أو التسوية، أو رسملة الكل.
///
/// أرقام سطور التسوية ثابتة على وقتها (مش بتتغير مع التعديلات بعدها).
class ProfitLine extends Equatable {
  /// ممكن يبقى `null` في البيانات القديمة.
  final int? shareholderId;
  final String shareholderName;

  /// رأس المال وقت التسوية (مش موجود في رسملة الكل).
  final num? contributedAmount;
  final num? percentage;

  /// الربح قبل نصيب الشركة.
  final num amount;
  final num companyPercentage;
  final num companyShare;
  final num shareholderShare;

  /// سند المساهم: `voucherNumber` في التسوية، و`receiptVoucherNumber` في
  /// رسملة الكل (⚠️ `paymentVoucherNumber` هناك سند الشركة).
  final String voucherNumber;

  /// رسملة الكل بس.
  final num? contributedAmountAfter;
  final String? capitalTreasuryName;

  const ProfitLine({
    this.shareholderId,
    this.shareholderName = '',
    this.contributedAmount,
    this.percentage,
    this.amount = 0,
    this.companyPercentage = 0,
    this.companyShare = 0,
    this.shareholderShare = 0,
    this.voucherNumber = '',
    this.contributedAmountAfter,
    this.capitalTreasuryName,
  });

  factory ProfitLine.fromJson(Map<String, dynamic> json) => ProfitLine(
    shareholderId: AppJson.toInt(json['shareholderId']),
    shareholderName: AppJson.string(json['shareholderName']) ?? '',
    contributedAmount: AppJson.toNum(json['contributedAmount']),
    percentage: AppJson.toNum(json['percentage']),
    amount: AppJson.toNum(json['amount']) ?? 0,
    companyPercentage: AppJson.toNum(json['companyPercentage']) ?? 0,
    companyShare: AppJson.toNum(json['companyShare']) ?? 0,
    shareholderShare: AppJson.toNum(json['shareholderShare']) ?? 0,
    voucherNumber:
        AppJson.string(json['receiptVoucherNumber']) ??
        AppJson.string(json['voucherNumber']) ??
        '',
    contributedAmountAfter: AppJson.toNum(json['contributedAmountAfter']),
    capitalTreasuryName: AppJson.string(json['capitalTreasuryName']),
  );

  /// المساهم ليه شاشة تفاصيل؟
  bool get hasShareholder => (shareholderId ?? 0) > 0;

  @override
  List<Object?> get props => [
    shareholderId,
    shareholderName,
    contributedAmount,
    percentage,
    amount,
    companyPercentage,
    companyShare,
    shareholderShare,
    voucherNumber,
    contributedAmountAfter,
    capitalTreasuryName,
  ];
}

/// `GET profit-settlement/preview`.
///
/// `search` بيأثر على [lines] بس، والإجماليات للكل.
class ProfitSettlementPreview extends Equatable {
  final int profitsTreasuryId;
  final String profitsTreasuryName;

  /// مجموع الأرباح المعلّقة الموجبة بس.
  final num totalAmount;
  final num totalShareholdersShare;
  final num totalCompanyShare;

  /// ربح الشركة المعلّق بنسبة رصيدها.
  final num companyOwnProfit;

  /// المساهمين اللي ربحهم أكبر من 0 بس (السالب بيفضل زي ما هو).
  final PaginatedResponse<ProfitLine> lines;

  const ProfitSettlementPreview({
    this.profitsTreasuryId = 0,
    this.profitsTreasuryName = '',
    this.totalAmount = 0,
    this.totalShareholdersShare = 0,
    this.totalCompanyShare = 0,
    this.companyOwnProfit = 0,
    this.lines = const PaginatedResponse(),
  });

  factory ProfitSettlementPreview.fromJson(Map<String, dynamic> json) =>
      ProfitSettlementPreview(
        profitsTreasuryId: AppJson.toInt(json['profitsTreasuryId']) ?? 0,
        profitsTreasuryName: AppJson.string(json['profitsTreasuryName']) ?? '',
        totalAmount: AppJson.toNum(json['totalAmount']) ?? 0,
        totalShareholdersShare:
            AppJson.toNum(json['totalShareholdersShare']) ?? 0,
        totalCompanyShare: AppJson.toNum(json['totalCompanyShare']) ?? 0,
        companyOwnProfit: AppJson.toNum(json['companyOwnProfit']) ?? 0,
        lines: PaginatedResponse<ProfitLine>.fromJson(
          json['lines'],
          ProfitLine.fromJson,
        ),
      );

  /// إجمالي اللي هيدخل رصيد الشركة.
  num get companyTotal => totalCompanyShare + companyOwnProfit;

  /// زرار التسوية والرسملة disabled لو مفيش حاجة تتوزع.
  bool get hasProfits => totalAmount != 0 || companyOwnProfit != 0;

  ProfitSettlementPreview copyWith({PaginatedResponse<ProfitLine>? lines}) =>
      ProfitSettlementPreview(
        profitsTreasuryId: profitsTreasuryId,
        profitsTreasuryName: profitsTreasuryName,
        totalAmount: totalAmount,
        totalShareholdersShare: totalShareholdersShare,
        totalCompanyShare: totalCompanyShare,
        companyOwnProfit: companyOwnProfit,
        lines: lines ?? this.lines,
      );

  @override
  List<Object?> get props => [
    profitsTreasuryId,
    profitsTreasuryName,
    totalAmount,
    totalShareholdersShare,
    totalCompanyShare,
    companyOwnProfit,
    lines,
  ];
}

/// طريقة تصفية الأرباح المعلّقة (الاتنين قيود دفترية، مفيش فلوس بتتحرك).
enum ProfitRunKind {
  /// الربح بيتصفّر ويزيد الأرباح المستلمة، ورأس المال مش بيتغير.
  settlement,

  /// نصيب المساهم بيتضاف لرأس ماله.
  capitalization,
}

/// نتيجة تسوية (رد `POST profit-settlement` و`GET profit-settlements/{id}`)
/// أو رسملة الكل (رد `POST capitalize-all-profits`).
///
/// تفاصيل التسوية مفيهاش الإجماليات الفرعية — بتتحسب من [lines].
class ProfitSettlement extends Equatable {
  final ProfitRunKind kind;

  /// رسملة الكل ملهاش id.
  final int? id;
  final DateTime? date;
  final String profitsTreasuryName;
  final num totalAmount;
  final num? _shareholdersShare;
  final num? _companyShare;
  final num? companyOwnProfit;
  final String? companyVoucherNumber;
  final num? companyProfitsTreasuryBalanceAfter;
  final String? notes;
  final List<ProfitLine> lines;

  const ProfitSettlement({
    required this.kind,
    this.id,
    this.date,
    this.profitsTreasuryName = '',
    this.totalAmount = 0,
    num? totalShareholdersShare,
    num? totalCompanyShare,
    this.companyOwnProfit,
    this.companyVoucherNumber,
    this.companyProfitsTreasuryBalanceAfter,
    this.notes,
    this.lines = const [],
  }) : _shareholdersShare = totalShareholdersShare,
       _companyShare = totalCompanyShare;

  factory ProfitSettlement.settlementFromJson(Map<String, dynamic> json) =>
      ProfitSettlement._fromJson(json, ProfitRunKind.settlement);

  factory ProfitSettlement.capitalizationFromJson(Map<String, dynamic> json) =>
      ProfitSettlement._fromJson(json, ProfitRunKind.capitalization);

  factory ProfitSettlement._fromJson(
    Map<String, dynamic> json,
    ProfitRunKind kind,
  ) => ProfitSettlement(
    kind: kind,
    id: AppJson.toInt(json['id']),
    date: AppFormat.parseDate(json['settlementDate'] ?? json['date']),
    profitsTreasuryName: AppJson.string(json['profitsTreasuryName']) ?? '',
    totalAmount:
        AppJson.toNum(json['totalAmount']) ??
        AppJson.toNum(json['totalCapitalized']) ??
        0,
    totalShareholdersShare: AppJson.toNum(json['totalShareholdersShare']),
    totalCompanyShare: AppJson.toNum(json['totalCompanyShare']),
    companyOwnProfit: AppJson.toNum(json['companyOwnProfit']),
    companyVoucherNumber: AppJson.string(json['companyVoucherNumber']),
    companyProfitsTreasuryBalanceAfter: AppJson.toNum(
      json['companyProfitsTreasuryBalanceAfter'],
    ),
    notes: AppJson.string(json['notes']),
    lines: AppJson.list(json['lines'], ProfitLine.fromJson),
  );

  bool get isCapitalization => kind == ProfitRunKind.capitalization;

  num get shareholdersShare =>
      _shareholdersShare ??
      lines.fold<num>(0, (sum, l) => sum + l.shareholderShare);

  /// نصيب الشركة من أرباح المساهمين.
  num get companyShare =>
      _companyShare ?? lines.fold<num>(0, (sum, l) => sum + l.companyShare);

  @override
  List<Object?> get props => [
    kind,
    id,
    date,
    profitsTreasuryName,
    totalAmount,
    _shareholdersShare,
    _companyShare,
    companyOwnProfit,
    companyVoucherNumber,
    companyProfitsTreasuryBalanceAfter,
    notes,
    lines,
  ];
}

/// عنصر سجل التسويات. التسويات مبتتعدلش ولا بتتحذف.
class SettlementSummary extends Equatable {
  final int id;
  final DateTime? settlementDate;
  final String profitsTreasuryName;
  final num totalAmount;
  final int shareholdersCount;
  final String? notes;

  const SettlementSummary({
    required this.id,
    this.settlementDate,
    this.profitsTreasuryName = '',
    this.totalAmount = 0,
    this.shareholdersCount = 0,
    this.notes,
  });

  factory SettlementSummary.fromJson(Map<String, dynamic> json) =>
      SettlementSummary(
        id: AppJson.toInt(json['id']) ?? 0,
        settlementDate: AppFormat.parseDate(json['settlementDate']),
        profitsTreasuryName: AppJson.string(json['profitsTreasuryName']) ?? '',
        totalAmount: AppJson.toNum(json['totalAmount']) ?? 0,
        shareholdersCount: AppJson.toInt(json['shareholdersCount']) ?? 0,
        notes: AppJson.string(json['notes']),
      );

  @override
  List<Object?> get props => [
    id,
    settlementDate,
    profitsTreasuryName,
    totalAmount,
    shareholdersCount,
    notes,
  ];
}

/// Body تنفيذ التسوية أو رسملة الكل — التاريخ والملاحظات بس، والخزنة
/// السيرفر مش بيستخدمها فبتتبعت 0.
class ProfitRunRequest extends Equatable {
  final DateTime date;
  final String notes;

  const ProfitRunRequest({required this.date, this.notes = ''});

  String? get _notes {
    final trimmed = notes.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  Map<String, dynamic> toSettlementJson() => {
    'treasuryId': 0,
    'date': AppFormat.apiDate(date),
    'notes': _notes,
  };

  Map<String, dynamic> toCapitalizeAllJson() => {
    'profitsTreasuryId': 0,
    'date': AppFormat.apiDate(date),
    'notes': _notes,
  };

  @override
  List<Object?> get props => [date, notes];
}
