import 'package:equatable/equatable.dart';

import '../../../core/helpers/helpers.dart';

/// الفصل المالي (`financial-separation`) — للأدمن بس، المندوب بياخد 403.
class FinancialSeparation extends Equatable {
  /// مجموع الخزن الحقيقية.
  final num treasury;

  /// باقي الأقساط على العملاء.
  final num receivables;

  /// المستحق للموردين.
  final num payables;

  /// قيمة المخزون بالتكلفة.
  final num inventoryValue;

  /// أرباح مستحقة للمساهمين (التزام).
  final num shareholdersDue;
  final num companySubAccountsBalance;

  /// موجب: المندوب عليه فلوس. سالب: الشركة عليها فلوس للمندوب.
  final num representativesSubAccountsDue;
  final num netSubAccountsBalance;
  final num totalShareholdersCapital;
  final num companyBalance;
  final int totalShareholdersCount;

  /// الخزن + المديونيات + المخزون − الموردين + حسابات الشركة الفرعية −
  /// مستحقات المساهمين + حسابات المناديب.
  final num netFinancialPosition;

  const FinancialSeparation({
    this.treasury = 0,
    this.receivables = 0,
    this.payables = 0,
    this.inventoryValue = 0,
    this.shareholdersDue = 0,
    this.companySubAccountsBalance = 0,
    this.representativesSubAccountsDue = 0,
    this.netSubAccountsBalance = 0,
    this.totalShareholdersCapital = 0,
    this.companyBalance = 0,
    this.totalShareholdersCount = 0,
    this.netFinancialPosition = 0,
  });

  factory FinancialSeparation.fromJson(Map<String, dynamic> json) {
    num n(String key) => AppJson.toNum(json[key]) ?? 0;
    return FinancialSeparation(
      treasury: n('treasury'),
      receivables: n('receivables'),
      payables: n('payables'),
      inventoryValue: n('inventoryValue'),
      shareholdersDue: n('shareholdersDue'),
      companySubAccountsBalance: n('companySubAccountsBalance'),
      representativesSubAccountsDue: n('representativesSubAccountsDue'),
      netSubAccountsBalance: n('netSubAccountsBalance'),
      totalShareholdersCapital: n('totalShareholdersCapital'),
      companyBalance: n('companyBalance'),
      totalShareholdersCount:
          AppJson.toInt(json['totalShareholdersCount']) ?? 0,
      netFinancialPosition: n('netFinancialPosition'),
    );
  }

  @override
  List<Object?> get props => [
    treasury,
    receivables,
    payables,
    inventoryValue,
    shareholdersDue,
    companySubAccountsBalance,
    representativesSubAccountsDue,
    netSubAccountsBalance,
    totalShareholdersCapital,
    companyBalance,
    totalShareholdersCount,
    netFinancialPosition,
  ];
}
