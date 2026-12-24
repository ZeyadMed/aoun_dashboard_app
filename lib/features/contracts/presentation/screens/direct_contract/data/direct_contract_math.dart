import 'package:equatable/equatable.dart';

import '../../../../../../core/helpers/helpers.dart';
import 'direct_contract_model_request.dart';

/// ملخص خطوة المراجعة — نفس معادلات الداشبورد بالحرف.
class DirectContractSummary extends Equatable {
  final bool isCash;
  final num profitRate;
  final int count;

  /// `max(0, cashPrice − downPayment)`.
  final num afterDown;
  final num profitAmount;

  /// الكاش: السعر. الآجل: الباقي بعد المقدم + الربح.
  final num totalAmount;
  final num totalCost;
  final num totalQuantity;

  /// `cashPrice − totalCost` — ممكن يبقى سالب.
  final num grossProfit;

  const DirectContractSummary({
    required this.isCash,
    required this.profitRate,
    required this.count,
    required this.afterDown,
    required this.profitAmount,
    required this.totalAmount,
    required this.totalCost,
    required this.totalQuantity,
    required this.grossProfit,
  });

  @override
  List<Object?> get props => [
    isCash,
    profitRate,
    count,
    afterDown,
    profitAmount,
    totalAmount,
    totalCost,
    totalQuantity,
    grossProfit,
  ];
}

/// حسابات العقد المباشر.
abstract final class DirectContractMath {
  const DirectContractMath._();

  /// القسط التلقائي (آجل ومش مخصص):
  ///
  /// ```
  /// remaining = cashPrice − downPayment
  /// remaining <= 0 → 0
  /// غير كده      → round2(remaining × (1 + profitRate/100) / count)
  /// ```
  static double autoInstallment({
    required num cashPrice,
    required num downPayment,
    required num profitRate,
    required int installmentsCount,
  }) {
    final remaining = cashPrice - downPayment;
    if (remaining <= 0 || installmentsCount <= 0) return 0;
    return AppFormat.round2(
      remaining * (1 + profitRate / 100) / installmentsCount,
    );
  }

  /// القسط الأخير لما القسط مخصص: `total − (count − 1) × installment`.
  static double lastInstallment({
    required num totalAmount,
    required int installmentsCount,
    required num installmentAmount,
  }) => AppFormat.round2(
    totalAmount - (installmentsCount - 1) * installmentAmount,
  );

  static DirectContractSummary summary({
    required bool isCash,
    required num cashPrice,
    required num downPayment,
    required num profitRate,
    required int installmentsCount,
    required List<DirectContractItem> items,
  }) {
    final rate = isCash ? 0 : profitRate;
    final count = installmentsCount < 1 ? 1 : installmentsCount;
    final rawAfter = cashPrice - downPayment;
    final afterDown = rawAfter < 0 ? 0 : rawAfter;
    final profitAmount = afterDown * rate / 100;
    final total = isCash ? cashPrice : afterDown + profitAmount;

    num totalCost = 0;
    num totalQty = 0;
    for (final item in items) {
      final qty = item.quantity < 1 ? 1 : item.quantity;
      totalCost += item.purchasePrice * qty;
      totalQty += qty;
    }

    return DirectContractSummary(
      isCash: isCash,
      profitRate: rate,
      count: count,
      afterDown: afterDown,
      profitAmount: profitAmount,
      totalAmount: total,
      totalCost: totalCost,
      totalQuantity: totalQty,
      grossProfit: cashPrice - totalCost,
    );
  }
}
