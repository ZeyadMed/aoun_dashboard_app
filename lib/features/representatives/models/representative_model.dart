import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';

import '../../../core/helpers/helpers.dart';

/// حالة المندوب. الـ lookup بيرجع النشطين بس.
enum RepresentativeStatus {
  active('Active', 'representatives.status.active'),
  onLeave('OnLeave', 'representatives.status.on_leave'),
  inactive('Inactive', 'representatives.status.inactive');

  const RepresentativeStatus(this.apiValue, this._key);

  final String apiValue;
  final String _key;

  String get label => _key.tr();

  /// القيمة الافتراضية [active] زي السيرفر لو الحقل مش متبعت.
  static RepresentativeStatus fromApi(dynamic value) {
    final raw = value?.toString().trim().toLowerCase() ?? '';
    return values.firstWhere(
      (e) => e.apiValue.toLowerCase() == raw,
      orElse: () => RepresentativeStatus.active,
    );
  }
}

/// صلاحيات المندوب.
///
/// ⚠️ للعرض بس — السيرفر مش بيمنع بيها أي عملية حالياً.
enum RepresentativePermission {
  salesAndCollection(
    'SalesAndCollection',
    'representatives.permission.sales_and_collection',
  ),
  salesOnly('SalesOnly', 'representatives.permission.sales_only'),
  collectionOnly('CollectionOnly', 'representatives.permission.collection_only');

  const RepresentativePermission(this.apiValue, this._key);

  final String apiValue;
  final String _key;

  String get label => _key.tr();

  static RepresentativePermission fromApi(dynamic value) {
    final raw = value?.toString().trim().toLowerCase() ?? '';
    return values.firstWhere(
      (e) => e.apiValue.toLowerCase() == raw,
      orElse: () => RepresentativePermission.salesAndCollection,
    );
  }
}

/// حساب الدخول المربوط بالمندوب.
class RepresentativeAppUser extends Equatable {
  /// GUID — ده اللي بيتبعت لـ `app-users/{id}/impersonate`.
  final String id;
  final String email;

  const RepresentativeAppUser({required this.id, this.email = ''});

  factory RepresentativeAppUser.fromJson(Map<String, dynamic> json) =>
      RepresentativeAppUser(
        id: AppJson.string(json['id']) ?? '',
        email: AppJson.string(json['email']) ??
            AppJson.string(json['userName']) ??
            '',
      );

  @override
  List<Object?> get props => [id, email];
}

/// مندوب — عنصر القائمة وتفاصيل `GET representatives/{id}` بنفس الشكل.
///
/// ⚠️ `treasury` في الرد هي خزنة الأرباح المعلوماتية (رصيدها مش رصيد
/// المندوب)، فمش بتتقري هنا خالص. الرصيد الحقيقي من `sub-treasuries`.
class Representative extends Equatable {
  final int id;
  final String fullName;
  final String phoneNumber;
  final RepresentativePermission permissions;

  /// نسبة العمولة الافتراضية — بتتنسخ لكل عقد جديد باسمه.
  final num profitRatePercent;

  /// من 0 لـ 5 نجوم.
  final int performanceRating;
  final RepresentativeStatus status;
  final RepresentativeAppUser? appUser;

  const Representative({
    required this.id,
    required this.fullName,
    this.phoneNumber = '',
    this.permissions = RepresentativePermission.salesAndCollection,
    this.profitRatePercent = 0,
    this.performanceRating = 0,
    this.status = RepresentativeStatus.active,
    this.appUser,
  });

  factory Representative.fromJson(Map<String, dynamic> json) {
    final appUser = AppJson.map(json['appUser']);
    return Representative(
      id: AppJson.toInt(json['id']) ?? 0,
      fullName: AppJson.string(json['fullName']) ?? '',
      phoneNumber: AppJson.string(json['phoneNumber']) ?? '',
      permissions: RepresentativePermission.fromApi(json['permissions']),
      profitRatePercent: AppJson.toNum(json['profitRatePercent']) ?? 0,
      performanceRating:
          (AppJson.toInt(json['performanceRating']) ?? 0).clamp(0, 5),
      status: RepresentativeStatus.fromApi(json['status']),
      appUser: appUser == null ? null : RepresentativeAppUser.fromJson(appUser),
    );
  }

  String get email => appUser?.email ?? '';

  /// فيه حساب دخول يقدر الأدمن يدخل بيه؟
  bool get canImpersonate => appUser?.id.isNotEmpty ?? false;

  @override
  List<Object?> get props => [
        id,
        fullName,
        phoneNumber,
        permissions,
        profitRatePercent,
        performanceRating,
        status,
        appUser,
      ];
}

/// خزن المندوب وعمولته — عنصر في `representatives/sub-treasuries`.
class RepresentativeTreasury extends Equatable {
  final int representativeId;
  final String representativeName;

  /// خزنة الأرباح المعلوماتية — مش الخزنة اللي فيها الفلوس.
  final int? treasuryId;
  final String treasuryName;

  /// الرصيد الحقيقي: مجموع خزنه التشغيلية. ممكن يبقى سالب.
  final num balance;
  final DateTime? lastActivityDate;
  final num totalSales;
  final num totalCost;

  /// ممكن يبقى سالب.
  final num totalProfit;

  /// إجمالي العمولة المكتسبة.
  final num accumulatedCommission;
  final num paidCommission;

  /// الإجمالي − المصروف، ومش بيقل عن صفر.
  final num outstandingCommission;
  final num revenueCommission;
  final num expenseCommission;

  const RepresentativeTreasury({
    required this.representativeId,
    this.representativeName = '',
    this.treasuryId,
    this.treasuryName = '',
    this.balance = 0,
    this.lastActivityDate,
    this.totalSales = 0,
    this.totalCost = 0,
    this.totalProfit = 0,
    this.accumulatedCommission = 0,
    this.paidCommission = 0,
    this.outstandingCommission = 0,
    this.revenueCommission = 0,
    this.expenseCommission = 0,
  });

  factory RepresentativeTreasury.fromJson(Map<String, dynamic> json) =>
      RepresentativeTreasury(
        representativeId: AppJson.toInt(json['representativeId']) ?? 0,
        representativeName: AppJson.string(json['representativeName']) ?? '',
        treasuryId: AppJson.toInt(json['treasuryId']),
        treasuryName: AppJson.string(json['treasuryName']) ?? '',
        balance: AppJson.toNum(json['balance']) ?? 0,
        lastActivityDate: AppFormat.parseDate(json['lastActivityDate']),
        totalSales: AppJson.toNum(json['totalSales']) ?? 0,
        totalCost: AppJson.toNum(json['totalCost']) ?? 0,
        totalProfit: AppJson.toNum(json['totalProfit']) ?? 0,
        accumulatedCommission:
            AppJson.toNum(json['accumulatedCommission']) ?? 0,
        paidCommission: AppJson.toNum(json['paidCommission']) ?? 0,
        outstandingCommission:
            AppJson.toNum(json['outstandingCommission']) ?? 0,
        revenueCommission: AppJson.toNum(json['revenueCommission']) ?? 0,
        expenseCommission: AppJson.toNum(json['expenseCommission']) ?? 0,
      );

  /// نسبة المصروف من الإجمالي (0..1) لشريط التقدّم.
  double get paidRatio {
    if (accumulatedCommission <= 0) return paidCommission > 0 ? 1 : 0;
    return (paidCommission / accumulatedCommission).clamp(0.0, 1.0);
  }

  bool get hasOutstanding => outstandingCommission > 0;

  @override
  List<Object?> get props => [
        representativeId,
        representativeName,
        treasuryId,
        treasuryName,
        balance,
        lastActivityDate,
        totalSales,
        totalCost,
        totalProfit,
        accumulatedCommission,
        paidCommission,
        outstandingCommission,
        revenueCommission,
        expenseCommission,
      ];
}
