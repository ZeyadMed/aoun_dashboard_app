import 'package:equatable/equatable.dart';

import '../../../../../../core/helpers/helpers.dart';
import '../../../../../../core/params/params.dart';

/// باراميترات القائمة السوداء.
class BlacklistParams extends Equatable {
  final PageParams page;

  /// بحث بالاسم أو التليفون أو الكود.
  final String search;

  const BlacklistParams({this.page = const PageParams(), this.search = ''});

  Map<String, dynamic> toQuery() => {
        ...page.toJson(),
        if (search.trim().isNotEmpty) 'search': search.trim(),
      };

  BlacklistParams copyWith({PageParams? page, String? search}) =>
      BlacklistParams(page: page ?? this.page, search: search ?? this.search);

  @override
  List<Object?> get props => [page, search];
}

/// عقد متأخر لعميل في القائمة السوداء.
class BlacklistContract extends Equatable {
  final int contractId;

  /// ممكن تبقى نص فاضي في العقود اللي فيها أكتر من منتج —
  /// استخدم [hasProductNames] واعرض "عقد #{contractId}" بدالها.
  final String productNames;
  final int overdueInstallmentsCount;
  final num totalOverdueAmount;

  /// تاريخ أحدث قسط متأخر في العقد ده.
  final DateTime? lastDueDate;

  const BlacklistContract({
    required this.contractId,
    this.productNames = '',
    this.overdueInstallmentsCount = 0,
    this.totalOverdueAmount = 0,
    this.lastDueDate,
  });

  factory BlacklistContract.fromJson(Map<String, dynamic> json) =>
      BlacklistContract(
        contractId: _toInt(json['contractId']) ?? 0,
        productNames: json['productNames']?.toString().trim() ?? '',
        overdueInstallmentsCount: _toInt(json['overdueInstallmentsCount']) ?? 0,
        totalOverdueAmount: _toNum(json['totalOverdueAmount']) ?? 0,
        lastDueDate: AppFormat.parseDate(json['lastDueDate']),
      );

  bool get hasProductNames => productNames.isNotEmpty;

  @override
  List<Object?> get props => [
        contractId,
        productNames,
        overdueInstallmentsCount,
        totalOverdueAmount,
        lastDueDate,
      ];
}

/// عميل متعثر في القائمة السوداء.
class BlacklistClient extends Equatable {
  final int id;
  final String fullName;
  final String phoneNumber;
  final String? clientCode;
  final int totalOverdueContracts;
  final int totalOverdueInstallments;
  final num totalOverdueAmount;
  final List<BlacklistContract> contracts;

  const BlacklistClient({
    required this.id,
    required this.fullName,
    this.phoneNumber = '',
    this.clientCode,
    this.totalOverdueContracts = 0,
    this.totalOverdueInstallments = 0,
    this.totalOverdueAmount = 0,
    this.contracts = const [],
  });

  factory BlacklistClient.fromJson(Map<String, dynamic> json) {
    final rawContracts = json['contracts'];

    return BlacklistClient(
      id: _toInt(json['id']) ?? 0,
      fullName: json['fullName']?.toString() ?? '',
      phoneNumber: json['phoneNumber']?.toString() ?? '',
      clientCode: _nullIfEmpty(json['clientCode']),
      totalOverdueContracts: _toInt(json['totalOverdueContracts']) ?? 0,
      totalOverdueInstallments: _toInt(json['totalOverdueInstallments']) ?? 0,
      totalOverdueAmount: _toNum(json['totalOverdueAmount']) ?? 0,
      contracts: rawContracts is List
          ? rawContracts
              .whereType<Map>()
              .map((e) =>
                  BlacklistContract.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
    );
  }

  @override
  List<Object?> get props => [
        id,
        fullName,
        phoneNumber,
        clientCode,
        totalOverdueContracts,
        totalOverdueInstallments,
        totalOverdueAmount,
        contracts,
      ];
}

int? _toInt(dynamic v) {
  if (v == null) return null;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString());
}

num? _toNum(dynamic v) {
  if (v == null) return null;
  if (v is num) return v;
  return num.tryParse(v.toString());
}

String? _nullIfEmpty(dynamic v) {
  final s = v?.toString().trim();
  return (s == null || s.isEmpty) ? null : s;
}
