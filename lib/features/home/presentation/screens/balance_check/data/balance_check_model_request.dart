import 'package:equatable/equatable.dart';

import '../../../../../../core/enum/app_enums.dart';
import '../../../../models/json_num.dart';

/// رد `GET /api/dashboard/balance-check`.
///
/// المعادلة: الأصول − الالتزامات = 0. لو [difference] مش صفر يبقى فيه
/// خلل في البيانات.
class BalanceCheck extends Equatable {
  final BalanceAssets assets;
  final BalanceObligations obligations;

  /// ممكن يبقى موجب أو سالب.
  final double difference;
  final bool isBalanced;

  const BalanceCheck({
    this.assets = const BalanceAssets(),
    this.obligations = const BalanceObligations(),
    this.difference = 0,
    this.isBalanced = true,
  });

  factory BalanceCheck.fromJson(Map<String, dynamic> json) => BalanceCheck(
        assets: BalanceAssets.fromJson(JsonNum.map(json['assets'])),
        obligations:
            BalanceObligations.fromJson(JsonNum.map(json['obligations'])),
        difference: JsonNum.toDouble(json['difference']),
        isBalanced: json['isBalanced'] as bool? ?? false,
      );

  @override
  List<Object?> get props => [assets, obligations, difference, isBalanced];
}

// ─── الأصول ───────────────────────────────────────────────────

class BalanceAssets extends Equatable {
  final double treasuriesTotal;
  final List<BalanceTreasury> treasuries;
  final BalanceReceivables receivables;
  final double inventoryTotal;
  final List<BalanceWarehouse> warehouses;
  final double subAccountsTotal;
  final List<BalanceSubAccount> subAccounts;
  final double total;

  const BalanceAssets({
    this.treasuriesTotal = 0,
    this.treasuries = const [],
    this.receivables = const BalanceReceivables(),
    this.inventoryTotal = 0,
    this.warehouses = const [],
    this.subAccountsTotal = 0,
    this.subAccounts = const [],
    this.total = 0,
  });

  factory BalanceAssets.fromJson(Map<String, dynamic> json) => BalanceAssets(
        treasuriesTotal: JsonNum.toDouble(json['treasuriesTotal']),
        treasuries: JsonNum.list(json['treasuries'])
            .map(BalanceTreasury.fromJson)
            .toList(),
        receivables:
            BalanceReceivables.fromJson(JsonNum.map(json['receivables'])),
        inventoryTotal: JsonNum.toDouble(json['inventoryTotal']),
        warehouses: JsonNum.list(json['warehouses'])
            .map(BalanceWarehouse.fromJson)
            .toList(),
        subAccountsTotal: JsonNum.toDouble(json['subAccountsTotal']),
        subAccounts: JsonNum.list(json['subAccounts'])
            .map(BalanceSubAccount.fromJson)
            .toList(),
        total: JsonNum.toDouble(json['total']),
      );

  @override
  List<Object?> get props => [
        treasuriesTotal,
        treasuries,
        receivables,
        inventoryTotal,
        warehouses,
        subAccountsTotal,
        subAccounts,
        total,
      ];
}

class BalanceTreasury extends Equatable {
  final int id;
  final String name;
  final TreasuryType type;
  final double balance;

  const BalanceTreasury({
    required this.id,
    required this.name,
    this.type = TreasuryType.unknown,
    this.balance = 0,
  });

  factory BalanceTreasury.fromJson(Map<String, dynamic> json) =>
      BalanceTreasury(
        id: JsonNum.toInt(json['id']),
        name: json['name']?.toString() ?? '',
        type: TreasuryType.fromApi(json['type']),
        balance: JsonNum.toDouble(json['balance']),
      );

  @override
  List<Object?> get props => [id, name, type, balance];
}

class BalanceReceivables extends Equatable {
  final double amount;
  final int contractsCount;
  final int installmentsCount;

  const BalanceReceivables({
    this.amount = 0,
    this.contractsCount = 0,
    this.installmentsCount = 0,
  });

  factory BalanceReceivables.fromJson(Map<String, dynamic> json) =>
      BalanceReceivables(
        amount: JsonNum.toDouble(json['amount']),
        contractsCount: JsonNum.toInt(json['contractsCount']),
        installmentsCount: JsonNum.toInt(json['installmentsCount']),
      );

  @override
  List<Object?> get props => [amount, contractsCount, installmentsCount];
}

class BalanceWarehouse extends Equatable {
  final int id;
  final String name;

  /// `decimal` على السيرفر.
  final double quantity;
  final double value;

  const BalanceWarehouse({
    required this.id,
    required this.name,
    this.quantity = 0,
    this.value = 0,
  });

  factory BalanceWarehouse.fromJson(Map<String, dynamic> json) =>
      BalanceWarehouse(
        id: JsonNum.toInt(json['id']),
        name: json['name']?.toString() ?? '',
        quantity: JsonNum.toDouble(json['quantity']),
        value: JsonNum.toDouble(json['value']),
      );

  @override
  List<Object?> get props => [id, name, quantity, value];
}

class BalanceSubAccount extends Equatable {
  final int id;
  final String name;

  /// ممكن يبقى `null`.
  final int? representativeId;
  final double balance;

  const BalanceSubAccount({
    required this.id,
    required this.name,
    this.representativeId,
    this.balance = 0,
  });

  factory BalanceSubAccount.fromJson(Map<String, dynamic> json) =>
      BalanceSubAccount(
        id: JsonNum.toInt(json['id']),
        name: json['name']?.toString() ?? '',
        representativeId: JsonNum.toIntOrNull(json['representativeId']),
        balance: JsonNum.toDouble(json['balance']),
      );

  @override
  List<Object?> get props => [id, name, representativeId, balance];
}

// ─── الالتزامات ───────────────────────────────────────────────

class BalanceObligations extends Equatable {
  final double shareholdersCapitalTotal;

  /// ⚠️ للعرض بس — محسوبة أصلاً جوه [shareholdersCapitalTotal] (السطر
  /// اللي `id == 0`). **متجمعهاش تاني** في أي حساب.
  final double companyBalance;
  final List<BalanceShareholder> shareholders;
  final BalanceProfit profit;
  final double supplierPayablesTotal;
  final List<BalanceSupplier> suppliers;
  final double total;

  const BalanceObligations({
    this.shareholdersCapitalTotal = 0,
    this.companyBalance = 0,
    this.shareholders = const [],
    this.profit = const BalanceProfit(),
    this.supplierPayablesTotal = 0,
    this.suppliers = const [],
    this.total = 0,
  });

  factory BalanceObligations.fromJson(Map<String, dynamic> json) =>
      BalanceObligations(
        shareholdersCapitalTotal:
            JsonNum.toDouble(json['shareholdersCapitalTotal']),
        companyBalance: JsonNum.toDouble(json['companyBalance']),
        shareholders: JsonNum.list(json['shareholders'])
            .map(BalanceShareholder.fromJson)
            .toList(),
        profit: BalanceProfit.fromJson(JsonNum.map(json['profit'])),
        supplierPayablesTotal: JsonNum.toDouble(json['supplierPayablesTotal']),
        suppliers: JsonNum.list(json['suppliers'])
            .map(BalanceSupplier.fromJson)
            .toList(),
        total: JsonNum.toDouble(json['total']),
      );

  @override
  List<Object?> get props => [
        shareholdersCapitalTotal,
        companyBalance,
        shareholders,
        profit,
        supplierPayablesTotal,
        suppliers,
        total,
      ];
}

class BalanceShareholder extends Equatable {
  /// `0` = "الشركة".
  final int id;
  final String name;
  final double contributedAmount;

  const BalanceShareholder({
    required this.id,
    required this.name,
    this.contributedAmount = 0,
  });

  factory BalanceShareholder.fromJson(Map<String, dynamic> json) =>
      BalanceShareholder(
        id: JsonNum.toInt(json['id']),
        name: json['name']?.toString() ?? '',
        contributedAmount: JsonNum.toDouble(json['contributedAmount']),
      );

  bool get isCompany => id == 0;

  @override
  List<Object?> get props => [id, name, contributedAmount];
}

/// ربح العقود + الإيرادات − المصروفات − الموزع − العمولات = [totalProfit].
class BalanceProfit extends Equatable {
  final double grossContractsProfit;
  final double revenues;
  final double expenses;
  final double distributedProfit;
  final double representativeCommission;
  final double totalProfit;

  /// الربح الباقي في العقود لسه متحصّلش — للعرض بس، مش داخل في المعادلة.
  /// `null` لو السيرفر مش بيرجّعه.
  final double? remainingProfit;
  final List<RepresentativeRemainingProfit> remainingByRepresentative;

  const BalanceProfit({
    this.grossContractsProfit = 0,
    this.revenues = 0,
    this.expenses = 0,
    this.distributedProfit = 0,
    this.representativeCommission = 0,
    this.totalProfit = 0,
    this.remainingProfit,
    this.remainingByRepresentative = const [],
  });

  factory BalanceProfit.fromJson(Map<String, dynamic> json) => BalanceProfit(
        grossContractsProfit: JsonNum.toDouble(json['grossContractsProfit']),
        revenues: JsonNum.toDouble(json['revenues']),
        expenses: JsonNum.toDouble(json['expenses']),
        distributedProfit: JsonNum.toDouble(json['distributedProfit']),
        representativeCommission:
            JsonNum.toDouble(json['representativeCommission']),
        totalProfit: JsonNum.toDouble(json['totalProfit']),
        remainingProfit: json['remainingProfit'] == null
            ? null
            : JsonNum.toDouble(json['remainingProfit']),
        remainingByRepresentative: [
          for (final item in json['remainingProfitByRepresentative'] is List
              ? json['remainingProfitByRepresentative'] as List
              : const [])
            if (item is Map)
              RepresentativeRemainingProfit.fromJson(
                Map<String, dynamic>.from(item),
              ),
        ],
      );

  @override
  List<Object?> get props => [
        grossContractsProfit,
        revenues,
        expenses,
        distributedProfit,
        representativeCommission,
        totalProfit,
        remainingProfit,
        remainingByRepresentative,
      ];
}

/// الربح الباقي في عقود مندوب واحد (0 = الإدارة).
class RepresentativeRemainingProfit extends Equatable {
  final int id;
  final String name;
  final double amount;

  const RepresentativeRemainingProfit({
    required this.id,
    required this.name,
    this.amount = 0,
  });

  factory RepresentativeRemainingProfit.fromJson(Map<String, dynamic> json) =>
      RepresentativeRemainingProfit(
        id: JsonNum.toInt(json['representativeId']),
        name: json['representativeName']?.toString() ?? '',
        amount: JsonNum.toDouble(json['remainingProfit']),
      );

  bool get isManagement => id == 0;

  @override
  List<Object?> get props => [id, name, amount];
}

class BalanceSupplier extends Equatable {
  final int id;
  final String name;
  final int invoicesCount;
  final double outstanding;

  const BalanceSupplier({
    required this.id,
    required this.name,
    this.invoicesCount = 0,
    this.outstanding = 0,
  });

  factory BalanceSupplier.fromJson(Map<String, dynamic> json) =>
      BalanceSupplier(
        id: JsonNum.toInt(json['id']),
        name: json['name']?.toString() ?? '',
        invoicesCount: JsonNum.toInt(json['invoicesCount']),
        outstanding: JsonNum.toDouble(json['outstanding']),
      );

  @override
  List<Object?> get props => [id, name, invoicesCount, outstanding];
}
