import 'package:equatable/equatable.dart';

import '../../../../../../core/enum/app_enums.dart';
import '../../../../../../core/helpers/helpers.dart';
import '../../../../../../core/params/params.dart';
import '../../../../models/client_details_model.dart';

// ═════════════════════════════════════════════════════════════
// GET /clients/{id}
// ═════════════════════════════════════════════════════════════

/// بيانات العميل + عدّادات العقود.
class ClientDetailsResponse extends Equatable {
  final ClientDetails client;

  /// بيشمل كل العقود حتى الملغية. للمندوب: عقوده هو بس.
  final int totalContractsCount;
  final int overdueContractsCount;

  const ClientDetailsResponse({
    required this.client,
    this.totalContractsCount = 0,
    this.overdueContractsCount = 0,
  });

  factory ClientDetailsResponse.fromJson(Map<String, dynamic> json) {
    final rawClient = json['client'];
    return ClientDetailsResponse(
      client: ClientDetails.fromJson(
        rawClient is Map ? Map<String, dynamic>.from(rawClient) : const {},
      ),
      totalContractsCount: _toInt(json['totalContractsCount']) ?? 0,
      overdueContractsCount: _toInt(json['overdueContractsCount']) ?? 0,
    );
  }

  ClientDetailsResponse copyWith({ClientDetails? client}) =>
      ClientDetailsResponse(
        client: client ?? this.client,
        totalContractsCount: totalContractsCount,
        overdueContractsCount: overdueContractsCount,
      );

  @override
  List<Object?> get props =>
      [client, totalContractsCount, overdueContractsCount];
}

// ═════════════════════════════════════════════════════════════
// GET /clients/{clientId}/statement?contractId=
// ═════════════════════════════════════════════════════════════

/// كشف حساب مختصر لعقد واحد.
class ClientStatement extends Equatable {
  final int clientId;
  final String clientName;
  final int contractId;

  /// `null` في العقود اللي فيها أكتر من منتج.
  final String? productName;
  final num totalContractAmount;
  final num totalPaid;
  final num totalRemaining;
  final num overdueAmount;

  const ClientStatement({
    required this.clientId,
    required this.contractId,
    this.clientName = '',
    this.productName,
    this.totalContractAmount = 0,
    this.totalPaid = 0,
    this.totalRemaining = 0,
    this.overdueAmount = 0,
  });

  factory ClientStatement.fromJson(Map<String, dynamic> json) =>
      ClientStatement(
        clientId: _toInt(json['clientId']) ?? 0,
        clientName: json['clientName']?.toString() ?? '',
        contractId: _toInt(json['contractId']) ?? 0,
        productName: _nullIfEmpty(json['productName']),
        totalContractAmount: _toNum(json['totalContractAmount']) ?? 0,
        totalPaid: _toNum(json['totalPaid']) ?? 0,
        totalRemaining: _toNum(json['totalRemaining']) ?? 0,
        overdueAmount: _toNum(json['overdueAmount']) ?? 0,
      );

  @override
  List<Object?> get props => [
        clientId,
        clientName,
        contractId,
        productName,
        totalContractAmount,
        totalPaid,
        totalRemaining,
        overdueAmount,
      ];
}

// ═════════════════════════════════════════════════════════════
// GET /clients/{clientId}/contracts
// ═════════════════════════════════════════════════════════════

/// باراميترات عقود العميل.
///
/// [representativeId] و[representativeName] للأدمن بس.
class ClientContractsParams extends Equatable {
  /// قيمة [representativeId] اللي معناها "عقود الإدارة".
  static const int managementRepresentativeId = 0;

  final PageParams page;

  /// مندوب معين، و[managementRepresentativeId] (0) = عقود الإدارة،
  /// و`null` = الكل.
  final int? representativeId;

  /// بحث باسم المندوب.
  final String? representativeName;

  const ClientContractsParams({
    this.page = const PageParams(pageSize: 10),
    this.representativeId,
    this.representativeName,
  });

  Map<String, dynamic> toQuery() => {
        ...page.toJson(),
        'representativeId': ?representativeId,
        if (representativeName != null && representativeName!.trim().isNotEmpty)
          'representativeName': representativeName!.trim(),
      };

  ClientContractsParams copyWith({PageParams? page}) => ClientContractsParams(
        page: page ?? this.page,
        representativeId: representativeId,
        representativeName: representativeName,
      );

  /// بتغيّر فلتر المندوب. `null` بتشيل الفلتر.
  ClientContractsParams withRepresentative(int? id, {String? name}) =>
      ClientContractsParams(
        page: page.copyWith(pageIndex: 1),
        representativeId: id,
        representativeName: name,
      );

  @override
  List<Object?> get props => [page, representativeId, representativeName];
}

/// منتج جوه العقد.
class ContractItem extends Equatable {
  final int productId;
  final String productName;
  final int quantity;
  final num purchasePrice;

  const ContractItem({
    required this.productId,
    this.productName = '',
    this.quantity = 1,
    this.purchasePrice = 0,
  });

  factory ContractItem.fromJson(Map<String, dynamic> json) => ContractItem(
        productId: _toInt(json['productId']) ?? 0,
        productName: json['productName']?.toString() ?? '',
        quantity: _toInt(json['quantity']) ?? 1,
        purchasePrice: _toNum(json['purchasePrice']) ?? 0,
      );

  @override
  List<Object?> get props => [productId, productName, quantity, purchasePrice];
}

/// عقد من عقود العميل.
class ClientContract extends Equatable {
  final int id;
  final bool isDirectContract;
  final List<ContractItem> items;

  /// الخزنة اللي استلمت المقدم، و`null` لو مفيش مقدم.
  final int? treasuryId;
  final int quantity;
  final DateTime? dateOfSale;
  final int? representativeId;
  final String? representativeName;

  /// إجمالي تكلفة العقد — **للأدمن بس**، بيتخفى عن المندوب.
  final num purchasePrice;
  final num cashPrice;
  final num downPayment;
  final num profitRate;
  final int installmentsCount;
  final num installmentAmount;
  final PaymentFrequency paymentFrequency;
  final PaymentType paymentType;
  final DateTime? firstInstallmentDate;
  final ContractStatus status;
  final String? notes;
  final DateTime? createdAt;
  final num totalContractAmount;
  final num totalPaid;
  final num remainingAmount;

  /// المتأخر في العقد — `null` لو السيرفر مش بيرجّعه في الليستة.
  final num? overdueAmount;

  const ClientContract({
    required this.id,
    this.isDirectContract = false,
    this.items = const [],
    this.treasuryId,
    this.quantity = 0,
    this.dateOfSale,
    this.representativeId,
    this.representativeName,
    this.purchasePrice = 0,
    this.cashPrice = 0,
    this.downPayment = 0,
    this.profitRate = 0,
    this.installmentsCount = 0,
    this.installmentAmount = 0,
    this.paymentFrequency = PaymentFrequency.unknown,
    this.paymentType = PaymentType.unknown,
    this.firstInstallmentDate,
    this.status = ContractStatus.unknown,
    this.notes,
    this.createdAt,
    this.totalContractAmount = 0,
    this.totalPaid = 0,
    this.remainingAmount = 0,
    this.overdueAmount,
  });

  factory ClientContract.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];

    return ClientContract(
      id: _toInt(json['id']) ?? 0,
      isDirectContract: json['isDirectContract'] as bool? ?? false,
      items: rawItems is List
          ? rawItems
              .whereType<Map>()
              .map((e) => ContractItem.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
      treasuryId: _toInt(json['treasuryId']),
      quantity: _toInt(json['quantity']) ?? 0,
      dateOfSale: AppFormat.parseDate(json['dateOfSale']),
      representativeId: _toInt(json['representativeId']),
      representativeName: _nullIfEmpty(json['representativeName']),
      purchasePrice: _toNum(json['purchasePrice']) ?? 0,
      cashPrice: _toNum(json['cashPrice']) ?? 0,
      downPayment: _toNum(json['downPayment']) ?? 0,
      profitRate: _toNum(json['profitRate']) ?? 0,
      installmentsCount: _toInt(json['installmentsCount']) ?? 0,
      installmentAmount: _toNum(json['installmentAmount']) ?? 0,
      paymentFrequency: PaymentFrequency.fromApi(json['paymentFrequency']),
      paymentType: PaymentType.fromApi(json['paymentType']),
      firstInstallmentDate: AppFormat.parseDate(json['firstInstallmentDate']),
      status: ContractStatus.fromApi(json['status']),
      notes: _nullIfEmpty(json['notes']),
      createdAt: AppFormat.parseDate(json['createdAt']),
      totalContractAmount: _toNum(json['totalContractAmount']) ?? 0,
      totalPaid: _toNum(json['totalPaid']) ?? 0,
      remainingAmount: _toNum(json['remainingAmount']) ?? 0,
      overdueAmount: _toNum(json['overdueAmount']),
    );
  }

  /// نشط وعليه باقي — بيتحصّل ويتبعت عليه تذكير.
  bool get isDue => status == ContractStatus.active && remainingAmount > 0;

  /// أسماء المنتجات مفصولة بـ "، "، و`null` لو العقد ملهوش منتجات باسم.
  String? get productNames {
    final names = items
        .map((e) => e.productName.trim())
        .where((name) => name.isNotEmpty)
        .toList();
    return names.isEmpty ? null : names.join('، ');
  }

  /// نسبة المدفوع من إجمالي العقد (0 → 1).
  double get paidRatio {
    if (totalContractAmount <= 0) return 0;
    return (totalPaid / totalContractAmount).clamp(0.0, 1.0).toDouble();
  }

  @override
  List<Object?> get props => [
        id,
        isDirectContract,
        items,
        treasuryId,
        quantity,
        dateOfSale,
        representativeId,
        representativeName,
        purchasePrice,
        cashPrice,
        downPayment,
        profitRate,
        installmentsCount,
        installmentAmount,
        paymentFrequency,
        paymentType,
        firstInstallmentDate,
        status,
        notes,
        createdAt,
        totalContractAmount,
        totalPaid,
        remainingAmount,
        overdueAmount,
      ];
}

/// ملخص محسوب على **كل** عقود العميل، مش الصفحة الحالية بس.
class ContractsSummary extends Equatable {
  final num totalContractsValue;
  final num totalRemaining;
  final num totalOverdue;

  const ContractsSummary({
    this.totalContractsValue = 0,
    this.totalRemaining = 0,
    this.totalOverdue = 0,
  });

  factory ContractsSummary.fromJson(dynamic json) {
    if (json is! Map) return const ContractsSummary();
    return ContractsSummary(
      totalContractsValue: _toNum(json['totalContractsValue']) ?? 0,
      totalRemaining: _toNum(json['totalRemaining']) ?? 0,
      totalOverdue: _toNum(json['totalOverdue']) ?? 0,
    );
  }

  @override
  List<Object?> get props => [totalContractsValue, totalRemaining, totalOverdue];
}

/// رد عقود العميل: الملخص + صفحة العقود.
class ClientContractsResponse extends Equatable {
  final ContractsSummary summary;
  final PaginatedResponse<ClientContract> items;

  const ClientContractsResponse({
    this.summary = const ContractsSummary(),
    this.items = const PaginatedResponse<ClientContract>(),
  });

  factory ClientContractsResponse.fromJson(Map<String, dynamic> json) =>
      ClientContractsResponse(
        summary: ContractsSummary.fromJson(json['summary']),
        items: PaginatedResponse<ClientContract>.fromJson(
          json['items'],
          ClientContract.fromJson,
        ),
      );

  ClientContractsResponse appended(ClientContractsResponse next) =>
      ClientContractsResponse(
        summary: next.summary,
        items: items.appended(next.items, keyOf: (c) => c.id),
      );

  @override
  List<Object?> get props => [summary, items];
}

// ─── Parsing helpers ──────────────────────────────────────────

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
