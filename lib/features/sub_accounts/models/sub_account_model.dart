import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';

import '../../../core/helpers/helpers.dart';

/// حساب فرعي — عنصر في `GET sub-accounts`، أو `GET sub-accounts/{id}`، أو
/// `account` في الكشف.
///
/// [balance] > 0: صاحب الحساب سحب من الخزن أكتر ما ورّد (الفلوس عنده).
/// [balance] < 0: الشركة مديونة له. السالب مسموح.
class SubAccount extends Equatable {
  final int id;
  final String name;
  final String phoneNumber;
  final num balance;
  final DateTime? createdAt;

  /// `null` = تابع للإدارة.
  final int? representativeId;

  /// "الإدارة" لو [representativeId] = `null`.
  final String representativeName;

  const SubAccount({
    required this.id,
    this.name = '',
    this.phoneNumber = '',
    this.balance = 0,
    this.createdAt,
    this.representativeId,
    this.representativeName = '',
  });

  factory SubAccount.fromJson(Map<String, dynamic> json) => SubAccount(
    id: AppJson.toInt(json['id']) ?? 0,
    name: AppJson.string(json['name']) ?? '',
    phoneNumber: AppJson.string(json['phoneNumber']) ?? '',
    balance: AppJson.toNum(json['balance']) ?? 0,
    createdAt: AppFormat.parseDate(json['createdAt']),
    representativeId: AppJson.toInt(json['representativeId']),
    representativeName: AppJson.string(json['representativeName']) ?? '',
  );

  bool get isManagement => representativeId == null || representativeId == 0;

  /// اسم المالك للعرض (لو السيرفر مرجّعش الاسم).
  String get ownerName => representativeName.isNotEmpty
      ? representativeName
      : (isManagement ? 'sub_accounts.management'.tr() : '');

  /// الحذف مسموح بس لو الرصيد صفر.
  bool get canDelete => balance == 0;

  SubAccount copyWith({num? balance}) => SubAccount(
    id: id,
    name: name,
    phoneNumber: phoneNumber,
    balance: balance ?? this.balance,
    createdAt: createdAt,
    representativeId: representativeId,
    representativeName: representativeName,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    phoneNumber,
    balance,
    createdAt,
    representativeId,
    representativeName,
  ];
}

/// Body إضافة حساب أو تعديله.
class SubAccountFormRequest extends Equatable {
  final String name;
  final String phoneNumber;

  /// - `null`: مش بيتبعت (المندوب، أو "سيب المالك زي ما هو" في التعديل).
  /// - `0`: الإدارة.
  /// - أكبر من 0: المندوب ده.
  final int? representativeId;

  const SubAccountFormRequest({
    required this.name,
    required this.phoneNumber,
    this.representativeId,
  });

  Map<String, dynamic> toJson() => {
    'name': name.trim(),
    'phoneNumber': phoneNumber.trim(),
    'representativeId': ?representativeId,
  };

  @override
  List<Object?> get props => [name, phoneNumber, representativeId];
}

/// ترتيب ليستة الحسابات. [newest] = من غير `sort` (الأحدث الأول).
enum SubAccountSort {
  newest(null, 'sub_accounts.sort_newest'),
  balanceDesc('balanceDesc', 'sub_accounts.sort_balance_desc'),
  balanceAsc('balanceAsc', 'sub_accounts.sort_balance_asc'),
  nameAsc('nameAsc', 'sub_accounts.sort_name_asc'),
  nameDesc('nameDesc', 'sub_accounts.sort_name_desc');

  const SubAccountSort(this.apiValue, this._key);

  final String? apiValue;
  final String _key;

  String get label => _key.tr();
}

/// فلاتر ليستة الحسابات (البحث في الـ bloc).
class SubAccountsFilter extends Equatable {
  /// - `null`: كل الحسابات.
  /// - `0`: حسابات الإدارة بس.
  /// - أكبر من 0: حسابات المندوب ده.
  final int? representativeId;

  /// اسم المندوب المختار — للعرض على الـ Chip بس.
  final String? representativeName;
  final SubAccountSort sort;

  const SubAccountsFilter({
    this.representativeId,
    this.representativeName,
    this.sort = SubAccountSort.newest,
  });

  static const int managementId = 0;

  bool get isManagement => representativeId == managementId;

  bool get isRepresentative => (representativeId ?? 0) > 0;

  SubAccountsFilter withOwner(int? id, {String? name}) => SubAccountsFilter(
    representativeId: id,
    representativeName: name,
    sort: sort,
  );

  SubAccountsFilter withSort(SubAccountSort sort) => SubAccountsFilter(
    representativeId: representativeId,
    representativeName: representativeName,
    sort: sort,
  );

  Map<String, dynamic> toQuery() => {
    'representativeId': ?representativeId,
    'sort': ?sort.apiValue,
  };

  @override
  List<Object?> get props => [representativeId, representativeName, sort];
}
