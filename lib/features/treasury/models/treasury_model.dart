import 'package:equatable/equatable.dart';

import '../../../core/enum/app_enums.dart';
import '../../../core/helpers/helpers.dart';

/// خزنة — عنصر في `GET treasuries` أو `GET treasuries/{id}`.
///
/// الرصيد ممكن يبقى سالب (مسموح في كل العمليات).
class Treasury extends Equatable {
  final int id;
  final String name;
  final num currentBalance;
  final TreasuryType type;
  final bool isActive;

  /// بس لو [type] = `SubRepresentative`.
  final int? representativeId;
  final String? representativeName;

  /// بتظهر لكل المناديب (وأي مندوب يقدر يستخدمها لو مفعّلة).
  final bool sharedWithAllRepresentatives;

  const Treasury({
    required this.id,
    required this.name,
    this.currentBalance = 0,
    this.type = TreasuryType.unknown,
    this.isActive = true,
    this.representativeId,
    this.representativeName,
    this.sharedWithAllRepresentatives = false,
  });

  factory Treasury.fromJson(Map<String, dynamic> json) => Treasury(
    id: AppJson.toInt(json['id']) ?? 0,
    name: AppJson.string(json['name']) ?? '',
    currentBalance: AppJson.toNum(json['currentBalance']) ?? 0,
    type: TreasuryType.fromApi(json['type']),
    isActive: AppJson.toBool(json['isActive']) ?? true,
    representativeId: AppJson.toInt(json['representativeId']),
    representativeName: AppJson.string(json['representativeName']),
    sharedWithAllRepresentatives:
        AppJson.toBool(json['sharedWithAllRepresentatives']) ?? false,
  );

  /// الخزنة تنفع تتختار في أي picker (مفعّلة ومش أرباح).
  bool get isSelectable => isActive && !type.isProfits;

  Treasury copyWith({bool? isActive, num? currentBalance}) => Treasury(
    id: id,
    name: name,
    currentBalance: currentBalance ?? this.currentBalance,
    type: type,
    isActive: isActive ?? this.isActive,
    representativeId: representativeId,
    representativeName: representativeName,
    sharedWithAllRepresentatives: sharedWithAllRepresentatives,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    currentBalance,
    type,
    isActive,
    representativeId,
    representativeName,
    sharedWithAllRepresentatives,
  ];
}

/// Body إضافة خزنة أو تعديلها.
class TreasuryFormRequest extends Equatable {
  final String name;

  /// في الإضافة بس — بيتحط في الرصيد مباشرة من غير حركة ولا سند.
  final num? initialBalance;

  /// `Main` / `SubRepresentative` / `Bank` بس.
  final TreasuryType type;
  final bool isActive;

  /// مسموح بس لو [type] = `SubRepresentative`، وغير كده بيتبعت `null`.
  final int? representativeId;
  final bool sharedWithAllRepresentatives;

  const TreasuryFormRequest({
    required this.name,
    required this.type,
    this.initialBalance,
    this.isActive = true,
    this.representativeId,
    this.sharedWithAllRepresentatives = false,
  });

  /// بيبني الطلب من خزنة موجودة (لإيقافها بنفس بياناتها مثلاً).
  factory TreasuryFormRequest.from(Treasury t, {bool? isActive}) =>
      TreasuryFormRequest(
        name: t.name,
        type: t.type,
        isActive: isActive ?? t.isActive,
        representativeId: t.representativeId,
        sharedWithAllRepresentatives: t.sharedWithAllRepresentatives,
      );

  /// [create] = `false` → من غير `initialBalance` (الرصيد مبيتعدلش من هنا).
  Map<String, dynamic> toJson({required bool create}) => {
    'name': name.trim(),
    if (create) 'initialBalance': initialBalance ?? 0,
    'type': type.apiValue,
    'isActive': isActive,
    'representativeId': type == TreasuryType.subRepresentative
        ? representativeId
        : null,
    'sharedWithAllRepresentatives': sharedWithAllRepresentatives,
  };

  @override
  List<Object?> get props => [
    name,
    initialBalance,
    type,
    isActive,
    representativeId,
    sharedWithAllRepresentatives,
  ];
}
