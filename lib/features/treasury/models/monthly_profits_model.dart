import 'package:equatable/equatable.dart';

import '../../../core/helpers/helpers.dart';

/// الأرباح الشهرية (`treasuries/monthly-profits`).
///
/// في عرض المندوب أرقام الشركة والمساهمين بترجع 0، و`shareholders` فاضية.
class MonthlyProfits extends Equatable {
  final int year;
  final ProfitsTreasuries treasuries;
  final ProfitsSummary summary;

  /// دايماً 12 شهر، و[salesTotal] إجمالي السنة (`month = 0`).
  final List<MonthSalesProfit> salesMonths;
  final MonthSalesProfit? salesTotal;
  final List<MonthProfitDistribution> distributionMonths;
  final MonthProfitDistribution? distributionTotal;

  /// شرح جاهز لكل رقم — بالـ [ProfitExplanation.field].
  final List<ProfitExplanation> explanations;

  const MonthlyProfits({
    required this.year,
    this.treasuries = const ProfitsTreasuries(),
    this.summary = const ProfitsSummary(),
    this.salesMonths = const [],
    this.salesTotal,
    this.distributionMonths = const [],
    this.distributionTotal,
    this.explanations = const [],
  });

  factory MonthlyProfits.fromJson(Map<String, dynamic> json) {
    final sales = AppJson.map(json['monthlySalesProfits']) ?? const {};
    final dist = AppJson.map(json['monthlyProfitDistribution']) ?? const {};
    final salesTotal = AppJson.map(sales['total']);
    final distTotal = AppJson.map(dist['total']);
    return MonthlyProfits(
      year: AppJson.toInt(json['year']) ?? DateTime.now().year,
      treasuries: ProfitsTreasuries.fromJson(
        AppJson.map(json['treasuries']) ?? const {},
      ),
      summary: ProfitsSummary.fromJson(
        AppJson.map(json['summary']) ?? const {},
      ),
      salesMonths: AppJson.list(sales['months'], MonthSalesProfit.fromJson),
      salesTotal: salesTotal == null
          ? null
          : MonthSalesProfit.fromJson(salesTotal),
      distributionMonths: AppJson.list(
        dist['months'],
        MonthProfitDistribution.fromJson,
      ),
      distributionTotal: distTotal == null
          ? null
          : MonthProfitDistribution.fromJson(distTotal),
      explanations: AppJson.list(
        json['explanations'],
        ProfitExplanation.fromJson,
      ),
    );
  }

  /// شرح حقل بمساره (`treasuries.profitsTreasury`)، و`null` لو مش موجود.
  ProfitExplanation? explain(String field) {
    for (final e in explanations) {
      if (e.field == field) return e;
    }
    return null;
  }

  /// توزيع شهر معيّن (1..12).
  MonthProfitDistribution? distributionOf(int month) {
    for (final m in distributionMonths) {
      if (m.month == month) return m;
    }
    return null;
  }

  @override
  List<Object?> get props => [
    year,
    treasuries,
    summary,
    salesMonths,
    salesTotal,
    distributionMonths,
    distributionTotal,
    explanations,
  ];
}

class ProfitsTreasuries extends Equatable {
  /// `companyPendingShare + shareholdersPendingShare` — ممكن يبقى سالب.
  final num profitsTreasury;
  final num companyProfitsTreasury;
  final num representativesProfitsTotal;
  final List<RepresentativeProfit> representatives;
  final num companyPendingShare;
  final num companyOwnPendingProfit;
  final num shareholdersPendingShare;

  /// `companyProfitsTreasury + companyPendingShare`.
  final num companyTotalProfit;
  final List<ShareholderProfit> shareholders;

  const ProfitsTreasuries({
    this.profitsTreasury = 0,
    this.companyProfitsTreasury = 0,
    this.representativesProfitsTotal = 0,
    this.representatives = const [],
    this.companyPendingShare = 0,
    this.companyOwnPendingProfit = 0,
    this.shareholdersPendingShare = 0,
    this.companyTotalProfit = 0,
    this.shareholders = const [],
  });

  factory ProfitsTreasuries.fromJson(Map<String, dynamic> json) {
    num n(String key) => AppJson.toNum(json[key]) ?? 0;
    return ProfitsTreasuries(
      profitsTreasury: n('profitsTreasury'),
      companyProfitsTreasury: n('companyProfitsTreasury'),
      representativesProfitsTotal: n('representativesProfitsTotal'),
      representatives: AppJson.list(
        json['representatives'],
        RepresentativeProfit.fromJson,
      ),
      companyPendingShare: n('companyPendingShare'),
      companyOwnPendingProfit: n('companyOwnPendingProfit'),
      shareholdersPendingShare: n('shareholdersPendingShare'),
      companyTotalProfit: n('companyTotalProfit'),
      shareholders: AppJson.list(
        json['shareholders'],
        ShareholderProfit.fromJson,
      ),
    );
  }

  @override
  List<Object?> get props => [
    profitsTreasury,
    companyProfitsTreasury,
    representativesProfitsTotal,
    representatives,
    companyPendingShare,
    companyOwnPendingProfit,
    shareholdersPendingShare,
    companyTotalProfit,
    shareholders,
  ];
}

class ProfitsSummary extends Equatable {
  final num totalProfits;
  final num distributedProfits;
  final num currentProfits;

  /// `netProfits − distributedProfits`.
  final num pendingProfits;
  final num collectedProfits;
  final num directRevenues;
  final num expenses;

  /// `collectedProfits + directRevenues − expenses`.
  final num netProfits;

  const ProfitsSummary({
    this.totalProfits = 0,
    this.distributedProfits = 0,
    this.currentProfits = 0,
    this.pendingProfits = 0,
    this.collectedProfits = 0,
    this.directRevenues = 0,
    this.expenses = 0,
    this.netProfits = 0,
  });

  factory ProfitsSummary.fromJson(Map<String, dynamic> json) {
    num n(String key) => AppJson.toNum(json[key]) ?? 0;
    return ProfitsSummary(
      totalProfits: n('totalProfits'),
      distributedProfits: n('distributedProfits'),
      currentProfits: n('currentProfits'),
      pendingProfits: n('pendingProfits'),
      collectedProfits: n('collectedProfits'),
      directRevenues: n('directRevenues'),
      expenses: n('expenses'),
      netProfits: n('netProfits'),
    );
  }

  @override
  List<Object?> get props => [
    totalProfits,
    distributedProfits,
    currentProfits,
    pendingProfits,
    collectedProfits,
    directRevenues,
    expenses,
    netProfits,
  ];
}

/// أرباح الشهر من المبيعات. [month] = 0 في إجمالي السنة.
class MonthSalesProfit extends Equatable {
  final int month;
  final String monthName;
  final bool isCurrentMonth;

  /// سعر الكاش − التكلفة.
  final num cashProfit;

  /// إجمالي البيع − سعر الكاش.
  final num installmentProfit;
  final num salesProfit;

  /// الربح من اللي اتحصّل في الشهر، من غير المقدم.
  final num collectedProfit;
  final num collectedFromInstallments;
  final num collectedFromCashSales;
  final num directRevenues;
  final num expenses;
  final num netProfit;

  const MonthSalesProfit({
    this.month = 0,
    this.monthName = '',
    this.isCurrentMonth = false,
    this.cashProfit = 0,
    this.installmentProfit = 0,
    this.salesProfit = 0,
    this.collectedProfit = 0,
    this.collectedFromInstallments = 0,
    this.collectedFromCashSales = 0,
    this.directRevenues = 0,
    this.expenses = 0,
    this.netProfit = 0,
  });

  factory MonthSalesProfit.fromJson(Map<String, dynamic> json) {
    num n(String key) => AppJson.toNum(json[key]) ?? 0;
    return MonthSalesProfit(
      month: AppJson.toInt(json['month']) ?? 0,
      monthName: AppJson.string(json['monthName']) ?? '',
      isCurrentMonth: AppJson.toBool(json['isCurrentMonth']) ?? false,
      cashProfit: n('cashProfit'),
      installmentProfit: n('installmentProfit'),
      salesProfit: n('salesProfit'),
      collectedProfit: n('collectedProfit'),
      collectedFromInstallments: n('collectedFromInstallments'),
      collectedFromCashSales: n('collectedFromCashSales'),
      directRevenues: n('directRevenues'),
      expenses: n('expenses'),
      netProfit: n('netProfit'),
    );
  }

  @override
  List<Object?> get props => [
    month,
    monthName,
    isCurrentMonth,
    cashProfit,
    installmentProfit,
    salesProfit,
    collectedProfit,
    collectedFromInstallments,
    collectedFromCashSales,
    directRevenues,
    expenses,
    netProfit,
  ];
}

/// توزيع أرباح الشهر. [month] = 0 في إجمالي السنة.
class MonthProfitDistribution extends Equatable {
  final int month;
  final String monthName;
  final num distributedProfit;
  final num netProfit;
  final num shareholdersPool;
  final num companyProfit;
  final num shareholdersProfit;
  final num representativesProfit;
  final List<RepresentativeMonthProfit> representatives;
  final List<ShareholderMonthProfit> shareholders;

  const MonthProfitDistribution({
    this.month = 0,
    this.monthName = '',
    this.distributedProfit = 0,
    this.netProfit = 0,
    this.shareholdersPool = 0,
    this.companyProfit = 0,
    this.shareholdersProfit = 0,
    this.representativesProfit = 0,
    this.representatives = const [],
    this.shareholders = const [],
  });

  factory MonthProfitDistribution.fromJson(Map<String, dynamic> json) {
    num n(String key) => AppJson.toNum(json[key]) ?? 0;
    return MonthProfitDistribution(
      month: AppJson.toInt(json['month']) ?? 0,
      monthName: AppJson.string(json['monthName']) ?? '',
      distributedProfit: n('distributedProfit'),
      netProfit: n('netProfit'),
      shareholdersPool: n('shareholdersPool'),
      companyProfit: n('companyProfit'),
      shareholdersProfit: n('shareholdersProfit'),
      representativesProfit: n('representativesProfit'),
      representatives: AppJson.list(
        json['representatives'],
        RepresentativeMonthProfit.fromJson,
      ),
      shareholders: AppJson.list(
        json['shareholders'],
        ShareholderMonthProfit.fromJson,
      ),
    );
  }

  @override
  List<Object?> get props => [
    month,
    monthName,
    distributedProfit,
    netProfit,
    shareholdersPool,
    companyProfit,
    shareholdersProfit,
    representativesProfit,
    representatives,
    shareholders,
  ];
}

/// رصيد أرباح مندوب في `treasuries.representatives`.
class RepresentativeProfit extends Equatable {
  final int representativeId;
  final String representativeName;
  final num amount;

  const RepresentativeProfit({
    required this.representativeId,
    this.representativeName = '',
    this.amount = 0,
  });

  factory RepresentativeProfit.fromJson(Map<String, dynamic> json) =>
      RepresentativeProfit(
        representativeId: AppJson.toInt(json['representativeId']) ?? 0,
        representativeName: AppJson.string(json['representativeName']) ?? '',
        amount: AppJson.toNum(json['amount']) ?? 0,
      );

  @override
  List<Object?> get props => [representativeId, representativeName, amount];
}

/// أرباح مساهم في `treasuries.shareholders`.
class ShareholderProfit extends Equatable {
  final int shareholderId;
  final String shareholderName;
  final num accruedProfit;
  final num companyPercentage;
  final num companyShare;
  final num shareholderShare;

  const ShareholderProfit({
    required this.shareholderId,
    this.shareholderName = '',
    this.accruedProfit = 0,
    this.companyPercentage = 0,
    this.companyShare = 0,
    this.shareholderShare = 0,
  });

  factory ShareholderProfit.fromJson(Map<String, dynamic> json) =>
      ShareholderProfit(
        shareholderId: AppJson.toInt(json['shareholderId']) ?? 0,
        shareholderName: AppJson.string(json['shareholderName']) ?? '',
        accruedProfit: AppJson.toNum(json['accruedProfit']) ?? 0,
        companyPercentage: AppJson.toNum(json['companyPercentage']) ?? 0,
        companyShare: AppJson.toNum(json['companyShare']) ?? 0,
        shareholderShare: AppJson.toNum(json['shareholderShare']) ?? 0,
      );

  @override
  List<Object?> get props => [
    shareholderId,
    shareholderName,
    accruedProfit,
    companyPercentage,
    companyShare,
    shareholderShare,
  ];
}

/// مندوب في توزيع شهر.
class RepresentativeMonthProfit extends Equatable {
  final int representativeId;
  final String representativeName;

  /// المصروف للمندوب فعلاً في الشهر.
  final num amount;

  /// المستحق في الشهر = [fromContracts] + [fromRevenues] − [fromExpenses].
  final num earned;
  final num fromContracts;
  final num fromRevenues;
  final num fromExpenses;

  const RepresentativeMonthProfit({
    required this.representativeId,
    this.representativeName = '',
    this.amount = 0,
    this.earned = 0,
    this.fromContracts = 0,
    this.fromRevenues = 0,
    this.fromExpenses = 0,
  });

  factory RepresentativeMonthProfit.fromJson(Map<String, dynamic> json) {
    num n(String key) => AppJson.toNum(json[key]) ?? 0;
    return RepresentativeMonthProfit(
      representativeId: AppJson.toInt(json['representativeId']) ?? 0,
      representativeName: AppJson.string(json['representativeName']) ?? '',
      amount: n('amount'),
      earned: n('earned'),
      fromContracts: n('fromContracts'),
      fromRevenues: n('fromRevenues'),
      fromExpenses: n('fromExpenses'),
    );
  }

  @override
  List<Object?> get props => [
    representativeId,
    representativeName,
    amount,
    earned,
    fromContracts,
    fromRevenues,
    fromExpenses,
  ];
}

/// مساهم في توزيع شهر.
class ShareholderMonthProfit extends Equatable {
  final int shareholderId;
  final String shareholderName;
  final num contributionPercentage;
  final num poolShare;
  final num companyPercentage;
  final num companyShare;
  final num shareholderShare;

  const ShareholderMonthProfit({
    required this.shareholderId,
    this.shareholderName = '',
    this.contributionPercentage = 0,
    this.poolShare = 0,
    this.companyPercentage = 0,
    this.companyShare = 0,
    this.shareholderShare = 0,
  });

  factory ShareholderMonthProfit.fromJson(Map<String, dynamic> json) {
    num n(String key) => AppJson.toNum(json[key]) ?? 0;
    return ShareholderMonthProfit(
      shareholderId: AppJson.toInt(json['shareholderId']) ?? 0,
      shareholderName: AppJson.string(json['shareholderName']) ?? '',
      contributionPercentage: n('contributionPercentage'),
      poolShare: n('poolShare'),
      companyPercentage: n('companyPercentage'),
      companyShare: n('companyShare'),
      shareholderShare: n('shareholderShare'),
    );
  }

  @override
  List<Object?> get props => [
    shareholderId,
    shareholderName,
    contributionPercentage,
    poolShare,
    companyPercentage,
    companyShare,
    shareholderShare,
  ];
}

/// شرح رقم: [field] هو مسار الحقل بأسماء الـ JSON (`treasuries.profitsTreasury`).
class ProfitExplanation extends Equatable {
  final String field;
  final String title;
  final String formula;

  const ProfitExplanation({
    required this.field,
    this.title = '',
    this.formula = '',
  });

  factory ProfitExplanation.fromJson(Map<String, dynamic> json) =>
      ProfitExplanation(
        field: AppJson.string(json['field']) ?? '',
        title: AppJson.string(json['title']) ?? '',
        formula: AppJson.string(json['formula']) ?? '',
      );

  @override
  List<Object?> get props => [field, title, formula];
}
