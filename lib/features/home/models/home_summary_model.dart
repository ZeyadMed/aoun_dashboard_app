import 'package:equatable/equatable.dart';

import 'json_num.dart';

/// رد `GET /api/dashboard/home-summary` — أرقام كروت المؤشرات.
///
/// للمندوب السيرفر بيحسب كل حاجة على عقوده وخزنه هو تلقائياً.
class HomeSummary extends Equatable {
  /// عدد العملاء اللي عندهم عقد نشط.
  final int installmentClientsCount;

  /// اللي اتعملهم عقد نشط تاريخ بيعه في الشهر الحالي.
  final int installmentClientsAddedThisMonth;

  /// الباقي غير المدفوع من كل أقساط العقود غير الملغاة.
  final double totalDuesAmount;
  final int totalDuesClientsCount;

  /// صافي تحصيل الأقساط الشهر ده (التحصيلات − الملغاة).
  final double collectedThisMonth;

  /// النمو عن الشهر اللي فات — ممكن تبقى سالبة، و`0` لو الشهر اللي فات صفر.
  final double collectedGrowthPercent;

  /// للأدمن: مجموع أرصدة الخزن الرئيسية. للمندوب: رصيد خزنة أرباحه.
  final double mainTreasuryBalance;

  /// ربح عقود الشهر قبل المصروفات والعمولات — ممكن يكون سالب.
  final double monthlyProfit;
  final double monthlyProfitMarginPercent;

  /// الربح التراكمي اللي لسه جوه الشركة. سالب = خسارة.
  final double totalProfit;
  final double distributedProfit;
  final double representativeCommission;
  final double totalExpenses;
  final double totalRevenues;

  /// ممكن تعدّي 100%.
  final double collectionRatePercent;
  final double collectionTargetPercent;

  final int delinquentClientsCount;
  final double delinquentAmount;

  final int excellentClientsCount;
  final double excellentPercent;

  /// منتجات نشطة إجمالي كميتها في كل المخازن أقل من 5.
  final int lowStockProductsCount;
  final double quarterTax;

  const HomeSummary({
    this.installmentClientsCount = 0,
    this.installmentClientsAddedThisMonth = 0,
    this.totalDuesAmount = 0,
    this.totalDuesClientsCount = 0,
    this.collectedThisMonth = 0,
    this.collectedGrowthPercent = 0,
    this.mainTreasuryBalance = 0,
    this.monthlyProfit = 0,
    this.monthlyProfitMarginPercent = 0,
    this.totalProfit = 0,
    this.distributedProfit = 0,
    this.representativeCommission = 0,
    this.totalExpenses = 0,
    this.totalRevenues = 0,
    this.collectionRatePercent = 0,
    this.collectionTargetPercent = 90,
    this.delinquentClientsCount = 0,
    this.delinquentAmount = 0,
    this.excellentClientsCount = 0,
    this.excellentPercent = 0,
    this.lowStockProductsCount = 0,
    this.quarterTax = 0,
  });

  factory HomeSummary.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> m(String key) => JsonNum.map(json[key]);
    double d(String key, String field) => JsonNum.toDouble(m(key)[field]);
    int i(String key, String field) => JsonNum.toInt(m(key)[field]);

    final target = m('collectionRate')['targetPercent'];

    return HomeSummary(
      installmentClientsCount: i('installmentClients', 'count'),
      installmentClientsAddedThisMonth:
          i('installmentClients', 'addedThisMonth'),
      totalDuesAmount: d('totalDues', 'amount'),
      totalDuesClientsCount: i('totalDues', 'clientsCount'),
      collectedThisMonth: d('collectedThisMonth', 'amount'),
      collectedGrowthPercent: d('collectedThisMonth', 'growthPercent'),
      mainTreasuryBalance: d('mainTreasury', 'balance'),
      monthlyProfit: d('monthlyProfit', 'amount'),
      monthlyProfitMarginPercent: d('monthlyProfit', 'marginPercent'),
      totalProfit: d('totalProfit', 'amount'),
      distributedProfit: d('distributedProfit', 'amount'),
      representativeCommission: d('representativeCommission', 'amount'),
      totalExpenses: d('totalExpenses', 'amount'),
      totalRevenues: d('totalRevenues', 'amount'),
      collectionRatePercent: d('collectionRate', 'percent'),
      collectionTargetPercent: target == null ? 90 : JsonNum.toDouble(target),
      delinquentClientsCount: i('delinquent', 'clientsCount'),
      delinquentAmount: d('delinquent', 'amount'),
      excellentClientsCount: i('excellentRating', 'clientsCount'),
      excellentPercent: d('excellentRating', 'percent'),
      lowStockProductsCount: i('lowStock', 'productsCount'),
      quarterTax: d('quarterTax', 'amount'),
    );
  }

  /// وصلنا للهدف؟ (أخضر لو أيوه، أحمر لو لأ).
  bool get reachedCollectionTarget =>
      collectionRatePercent >= collectionTargetPercent;

  @override
  List<Object?> get props => [
        installmentClientsCount,
        installmentClientsAddedThisMonth,
        totalDuesAmount,
        totalDuesClientsCount,
        collectedThisMonth,
        collectedGrowthPercent,
        mainTreasuryBalance,
        monthlyProfit,
        monthlyProfitMarginPercent,
        totalProfit,
        distributedProfit,
        representativeCommission,
        totalExpenses,
        totalRevenues,
        collectionRatePercent,
        collectionTargetPercent,
        delinquentClientsCount,
        delinquentAmount,
        excellentClientsCount,
        excellentPercent,
        lowStockProductsCount,
        quarterTax,
      ];
}
