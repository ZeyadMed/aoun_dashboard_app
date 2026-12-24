import 'package:equatable/equatable.dart';

import '../../../core/enum/app_enums.dart';
import '../../../core/helpers/helpers.dart';
import '../../../core/params/params.dart';
import 'representative_model.dart';

/// بيانات المندوب في رأس كشف الحساب.
class StatementRepresentative extends Equatable {
  /// 0 = "الإدارة" (العقود اللي ملهاش مندوب).
  final int id;
  final String fullName;
  final String phoneNumber;
  final num profitRatePercent;
  final RepresentativeStatus status;

  /// الرصيد الحقيقي (مجموع خزنه التشغيلية).
  final num treasuryBalance;

  const StatementRepresentative({
    required this.id,
    this.fullName = '',
    this.phoneNumber = '',
    this.profitRatePercent = 0,
    this.status = RepresentativeStatus.active,
    this.treasuryBalance = 0,
  });

  factory StatementRepresentative.fromJson(Map<String, dynamic> json) =>
      StatementRepresentative(
        id: AppJson.toInt(json['id']) ?? 0,
        fullName: AppJson.string(json['fullName']) ?? '',
        phoneNumber: AppJson.string(json['phoneNumber']) ?? '',
        profitRatePercent: AppJson.toNum(json['profitRatePercent']) ?? 0,
        status: RepresentativeStatus.fromApi(json['status']),
        treasuryBalance: AppJson.toNum(json['treasuryBalance']) ?? 0,
      );

  @override
  List<Object?> get props =>
      [id, fullName, phoneNumber, profitRatePercent, status, treasuryBalance];
}

/// ملخص الكشف — مش بيتأثر بالبحث.
class StatementSummary extends Equatable {
  /// من غير الملغية.
  final int contractsCount;
  final int activeContractsCount;
  final num totalSales;
  final num totalCost;

  /// ممكن يبقى سالب.
  final num totalProfit;
  final num totalCommission;
  final num paidCommission;
  final num outstandingCommission;
  final num revenueCommission;
  final num expenseCommission;
  final DateTime? firstContractDate;
  final DateTime? lastContractDate;

  const StatementSummary({
    this.contractsCount = 0,
    this.activeContractsCount = 0,
    this.totalSales = 0,
    this.totalCost = 0,
    this.totalProfit = 0,
    this.totalCommission = 0,
    this.paidCommission = 0,
    this.outstandingCommission = 0,
    this.revenueCommission = 0,
    this.expenseCommission = 0,
    this.firstContractDate,
    this.lastContractDate,
  });

  factory StatementSummary.fromJson(Map<String, dynamic> json) =>
      StatementSummary(
        contractsCount: AppJson.toInt(json['contractsCount']) ?? 0,
        activeContractsCount: AppJson.toInt(json['activeContractsCount']) ?? 0,
        totalSales: AppJson.toNum(json['totalSales']) ?? 0,
        totalCost: AppJson.toNum(json['totalCost']) ?? 0,
        totalProfit: AppJson.toNum(json['totalProfit']) ?? 0,
        totalCommission: AppJson.toNum(json['totalCommission']) ?? 0,
        paidCommission: AppJson.toNum(json['paidCommission']) ?? 0,
        outstandingCommission:
            AppJson.toNum(json['outstandingCommission']) ?? 0,
        revenueCommission: AppJson.toNum(json['revenueCommission']) ?? 0,
        expenseCommission: AppJson.toNum(json['expenseCommission']) ?? 0,
        firstContractDate: AppFormat.parseDate(json['firstContractDate']),
        lastContractDate: AppFormat.parseDate(json['lastContractDate']),
      );

  @override
  List<Object?> get props => [
        contractsCount,
        activeContractsCount,
        totalSales,
        totalCost,
        totalProfit,
        totalCommission,
        paidCommission,
        outstandingCommission,
        revenueCommission,
        expenseCommission,
        firstContractDate,
        lastContractDate,
      ];
}

/// عقد في كشف حساب المندوب.
class StatementContract extends Equatable {
  final int contractId;
  final int clientId;
  final String clientName;

  /// أسماء المنتجات مفصولة بـ "، ".
  final String productName;
  final int quantity;
  final bool isDirectContract;

  /// المقدم + إجمالي الأقساط — اللي العميل هيدفعه فعلاً.
  final num saleAmount;
  final num cost;

  /// `saleAmount − cost`، وممكن يبقى سالب.
  final num profit;
  final num paidAmount;
  final num remainingAmount;
  final num overdueAmount;
  final int overdueInstallmentsCount;
  final num collectedProfit;
  final num remainingProfit;

  /// عمولة العقد كاملة.
  final num representativeCommission;

  /// الجزء المكتسب منها لحد النهارده.
  final num commission;
  final num representativeCommissionPercent;
  final ContractStatus status;
  final DateTime? dateOfSale;

  const StatementContract({
    required this.contractId,
    this.clientId = 0,
    this.clientName = '',
    this.productName = '',
    this.quantity = 0,
    this.isDirectContract = false,
    this.saleAmount = 0,
    this.cost = 0,
    this.profit = 0,
    this.paidAmount = 0,
    this.remainingAmount = 0,
    this.overdueAmount = 0,
    this.overdueInstallmentsCount = 0,
    this.collectedProfit = 0,
    this.remainingProfit = 0,
    this.representativeCommission = 0,
    this.commission = 0,
    this.representativeCommissionPercent = 0,
    this.status = ContractStatus.unknown,
    this.dateOfSale,
  });

  factory StatementContract.fromJson(Map<String, dynamic> json) =>
      StatementContract(
        contractId: AppJson.toInt(json['contractId']) ?? 0,
        clientId: AppJson.toInt(json['clientId']) ?? 0,
        clientName: AppJson.string(json['clientName']) ?? '',
        productName: AppJson.string(json['productName']) ?? '',
        quantity: AppJson.toInt(json['quantity']) ?? 0,
        isDirectContract: AppJson.toBool(json['isDirectContract']) ?? false,
        saleAmount: AppJson.toNum(json['saleAmount']) ?? 0,
        cost: AppJson.toNum(json['cost']) ?? 0,
        profit: AppJson.toNum(json['profit']) ?? 0,
        paidAmount: AppJson.toNum(json['paidAmount']) ?? 0,
        remainingAmount: AppJson.toNum(json['remainingAmount']) ?? 0,
        overdueAmount: AppJson.toNum(json['overdueAmount']) ?? 0,
        overdueInstallmentsCount:
            AppJson.toInt(json['overdueInstallmentsCount']) ?? 0,
        collectedProfit: AppJson.toNum(json['collectedProfit']) ?? 0,
        remainingProfit: AppJson.toNum(json['remainingProfit']) ?? 0,
        representativeCommission:
            AppJson.toNum(json['representativeCommission']) ?? 0,
        commission: AppJson.toNum(json['commission']) ?? 0,
        representativeCommissionPercent:
            AppJson.toNum(json['representativeCommissionPercent']) ?? 0,
        status: ContractStatus.fromApi(json['status']),
        dateOfSale: AppFormat.parseDate(json['dateOfSale']),
      );

  bool get isCancelled => status == ContractStatus.cancelled;

  bool get hasOverdue => overdueInstallmentsCount > 0;

  /// نسبة المدفوع من قيمة البيع (0..1).
  double get paidRatio {
    if (saleAmount <= 0) return 0;
    return (paidAmount / saleAmount).clamp(0.0, 1.0);
  }

  @override
  List<Object?> get props => [
        contractId,
        clientId,
        clientName,
        productName,
        quantity,
        isDirectContract,
        saleAmount,
        cost,
        profit,
        paidAmount,
        remainingAmount,
        overdueAmount,
        overdueInstallmentsCount,
        collectedProfit,
        remainingProfit,
        representativeCommission,
        commission,
        representativeCommissionPercent,
        status,
        dateOfSale,
      ];
}

/// مجموع كل الصفحات (من غير الملغية) — بيتأثر بالبحث.
class StatementTotals extends Equatable {
  final int contractsCount;
  final int quantity;
  final num saleAmount;
  final num cost;
  final num profit;
  final num paidAmount;
  final num remainingAmount;
  final num overdueAmount;
  final int overdueInstallmentsCount;
  final num collectedProfit;
  final num remainingProfit;
  final num representativeCommission;
  final num commission;

  const StatementTotals({
    this.contractsCount = 0,
    this.quantity = 0,
    this.saleAmount = 0,
    this.cost = 0,
    this.profit = 0,
    this.paidAmount = 0,
    this.remainingAmount = 0,
    this.overdueAmount = 0,
    this.overdueInstallmentsCount = 0,
    this.collectedProfit = 0,
    this.remainingProfit = 0,
    this.representativeCommission = 0,
    this.commission = 0,
  });

  factory StatementTotals.fromJson(Map<String, dynamic> json) =>
      StatementTotals(
        contractsCount: AppJson.toInt(json['contractsCount']) ?? 0,
        quantity: AppJson.toInt(json['quantity']) ?? 0,
        saleAmount: AppJson.toNum(json['saleAmount']) ?? 0,
        cost: AppJson.toNum(json['cost']) ?? 0,
        profit: AppJson.toNum(json['profit']) ?? 0,
        paidAmount: AppJson.toNum(json['paidAmount']) ?? 0,
        remainingAmount: AppJson.toNum(json['remainingAmount']) ?? 0,
        overdueAmount: AppJson.toNum(json['overdueAmount']) ?? 0,
        overdueInstallmentsCount:
            AppJson.toInt(json['overdueInstallmentsCount']) ?? 0,
        collectedProfit: AppJson.toNum(json['collectedProfit']) ?? 0,
        remainingProfit: AppJson.toNum(json['remainingProfit']) ?? 0,
        representativeCommission:
            AppJson.toNum(json['representativeCommission']) ?? 0,
        commission: AppJson.toNum(json['commission']) ?? 0,
      );

  @override
  List<Object?> get props => [
        contractsCount,
        quantity,
        saleAmount,
        cost,
        profit,
        paidAmount,
        remainingAmount,
        overdueAmount,
        overdueInstallmentsCount,
        collectedProfit,
        remainingProfit,
        representativeCommission,
        commission,
      ];
}

/// رد `representatives/{id}/statement` و`representatives/me/statement`.
class RepresentativeStatement extends Equatable {
  final StatementRepresentative representative;
  final StatementSummary summary;

  /// `count` فيها الملغية كمان.
  final PaginatedResponse<StatementContract> contracts;
  final StatementTotals totals;

  const RepresentativeStatement({
    required this.representative,
    this.summary = const StatementSummary(),
    this.contracts = const PaginatedResponse<StatementContract>(),
    this.totals = const StatementTotals(),
  });

  factory RepresentativeStatement.fromJson(Map<String, dynamic> json) =>
      RepresentativeStatement(
        representative: StatementRepresentative.fromJson(
          AppJson.map(json['representative']) ?? const {},
        ),
        summary: StatementSummary.fromJson(
          AppJson.map(json['summary']) ?? const {},
        ),
        contracts: PaginatedResponse<StatementContract>.fromJson(
          json['contracts'],
          StatementContract.fromJson,
        ),
        totals: StatementTotals.fromJson(
          AppJson.map(json['totals']) ?? const {},
        ),
      );

  /// صفحة عقود جديدة على الموجود، وأحدث ملخص ومجاميع.
  RepresentativeStatement appended(RepresentativeStatement next) =>
      RepresentativeStatement(
        representative: next.representative,
        summary: next.summary,
        totals: next.totals,
        contracts: contracts.appended(
          next.contracts,
          keyOf: (c) => c.contractId,
        ),
      );

  @override
  List<Object?> get props => [representative, summary, contracts, totals];
}
