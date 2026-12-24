import 'package:equatable/equatable.dart';

import '../../../core/helpers/helpers.dart';

/// مساهم — عنصر `GET shareholders` ورد `GET/POST/PUT shareholders/{id}`.
///
/// صف الشركة ([isCompany] / `id = 0`) بيظهر في القائمة بس: مينفعش يتفتح
/// تفاصيله (404) ولا يتعدّل ولا يتحذف، وتفاصيله في كشف أرباح الشركة.
class Shareholder extends Equatable {
  /// `id` صف الشركة في القائمة وفي كشف التصنيف.
  static const int companyId = 0;

  final int id;
  final String name;
  final String phoneNumber;
  final String? address;

  /// رأس المال: بيزيد بالإيداع والرسملة، وبيقل بالسحب. للشركة = رصيدها.
  final num contributedAmount;

  /// رأس المال ÷ (رأس مال المساهمين + رصيد الشركة) × 100.
  final num ownedPercentage;

  /// النسبة اللي الشركة بتاخدها من ربحه عند التسوية أو الرسملة (0 – 100).
  final num companyPercentage;

  /// صافي الأرباح اللي المساهم استلمها.
  final num totalProfitReceived;

  /// الربح المعلّق — ⚠️ ممكن يبقى سالب (خسارة).
  final num accruedProfit;

  /// بتتحدد وقت الإنشاء ومش بتتغير بعد كده.
  final int capitalTreasuryId;
  final String capitalTreasuryName;
  final String? notes;

  /// ملوش معنى في صف الشركة.
  final DateTime? createdAt;
  final bool isCompany;

  const Shareholder({
    required this.id,
    this.name = '',
    this.phoneNumber = '',
    this.address,
    this.contributedAmount = 0,
    this.ownedPercentage = 0,
    this.companyPercentage = 0,
    this.totalProfitReceived = 0,
    this.accruedProfit = 0,
    this.capitalTreasuryId = 0,
    this.capitalTreasuryName = '',
    this.notes,
    this.createdAt,
    this.isCompany = false,
  });

  factory Shareholder.fromJson(Map<String, dynamic> json) {
    final id = AppJson.toInt(json['id']) ?? 0;
    return Shareholder(
      id: id,
      name: AppJson.string(json['name']) ?? '',
      phoneNumber: AppJson.string(json['phoneNumber']) ?? '',
      address: AppJson.string(json['address']),
      contributedAmount: AppJson.toNum(json['contributedAmount']) ?? 0,
      ownedPercentage: AppJson.toNum(json['ownedPercentage']) ?? 0,
      companyPercentage: AppJson.toNum(json['companyPercentage']) ?? 0,
      totalProfitReceived: AppJson.toNum(json['totalProfitReceived']) ?? 0,
      accruedProfit: AppJson.toNum(json['accruedProfit']) ?? 0,
      capitalTreasuryId: AppJson.toInt(json['capitalTreasuryId']) ?? 0,
      capitalTreasuryName: AppJson.string(json['capitalTreasuryName']) ?? '',
      notes: AppJson.string(json['notes']),
      createdAt: AppFormat.parseDate(json['createdAt']),
      isCompany: AppJson.toBool(json['isCompany']) ?? id == companyId,
    );
  }

  /// نسبة الملكية من 0 لـ 1 (للـ progress).
  double get ownedRatio => (ownedPercentage / 100).clamp(0, 1).toDouble();

  /// "رسملة ربح" متاحة بس لو فيه ربح موجب.
  bool get canCapitalize => !isCompany && accruedProfit > 0;

  @override
  List<Object?> get props => [
    id,
    name,
    phoneNumber,
    address,
    contributedAmount,
    ownedPercentage,
    companyPercentage,
    totalProfitReceived,
    accruedProfit,
    capitalTreasuryId,
    capitalTreasuryName,
    notes,
    createdAt,
    isCompany,
  ];
}

/// `GET shareholders/summary`.
class ShareholdersSummary extends Equatable {
  /// من غير الشركة.
  final int shareholdersCount;
  final num totalShareholdersCapital;

  /// ⚠️ ممكن يبقى سالب.
  final num companyBalance;
  final num totalIncludingCompany;

  const ShareholdersSummary({
    this.shareholdersCount = 0,
    this.totalShareholdersCapital = 0,
    this.companyBalance = 0,
    this.totalIncludingCompany = 0,
  });

  factory ShareholdersSummary.fromJson(Map<String, dynamic> json) =>
      ShareholdersSummary(
        shareholdersCount: AppJson.toInt(json['shareholdersCount']) ?? 0,
        totalShareholdersCapital:
            AppJson.toNum(json['totalShareholdersCapital']) ?? 0,
        companyBalance: AppJson.toNum(json['companyBalance']) ?? 0,
        totalIncludingCompany:
            AppJson.toNum(json['totalIncludingCompany']) ?? 0,
      );

  @override
  List<Object?> get props => [
    shareholdersCount,
    totalShareholdersCapital,
    companyBalance,
    totalIncludingCompany,
  ];
}

/// خزنة في `shareholders/treasuries-lookup` — النشطة بس ومن غير خزن الأرباح.
class CapitalTreasury extends Equatable {
  final int id;
  final String name;
  final int? representativeId;
  final String? representativeName;

  const CapitalTreasury({
    required this.id,
    this.name = '',
    this.representativeId,
    this.representativeName,
  });

  factory CapitalTreasury.fromJson(Map<String, dynamic> json) =>
      CapitalTreasury(
        id: AppJson.toInt(json['id']) ?? 0,
        name: AppJson.string(json['name']) ?? '',
        representativeId: AppJson.toInt(json['representativeId']),
        representativeName: AppJson.string(json['representativeName']),
      );

  bool get isRepresentativeTreasury => representativeId != null;

  @override
  List<Object?> get props => [id, name, representativeId, representativeName];
}

/// Body إضافة مساهم ([toCreateJson]) أو تعديله ([toUpdateJson]).
///
/// التعديل مش بيغيّر رأس المال ولا الخزنة، و`address` / `notes` لو اتبعتوا
/// `null` بيتمسحوا.
class ShareholderFormRequest extends Equatable {
  final String name;
  final String phoneNumber;
  final String address;
  final num companyPercentage;
  final String notes;

  /// للإضافة بس.
  final num contributedAmount;
  final int? capitalTreasuryId;

  const ShareholderFormRequest({
    required this.name,
    required this.phoneNumber,
    required this.companyPercentage,
    this.address = '',
    this.notes = '',
    this.contributedAmount = 0,
    this.capitalTreasuryId,
  });

  static String? _orNull(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  Map<String, dynamic> toUpdateJson() => {
    'name': name.trim(),
    'phoneNumber': phoneNumber.trim(),
    'address': _orNull(address),
    'companyPercentage': companyPercentage,
    'notes': _orNull(notes),
  };

  Map<String, dynamic> toCreateJson() => {
    ...toUpdateJson(),
    'contributedAmount': contributedAmount,
    'capitalTreasuryId': capitalTreasuryId,
  };

  @override
  List<Object?> get props => [
    name,
    phoneNumber,
    address,
    companyPercentage,
    notes,
    contributedAmount,
    capitalTreasuryId,
  ];
}
