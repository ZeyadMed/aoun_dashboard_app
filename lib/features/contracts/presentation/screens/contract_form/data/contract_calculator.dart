import 'package:equatable/equatable.dart';

import '../../../../../../core/enum/app_enums.dart';
import '../../../../../../core/helpers/helpers.dart';

/// قسط في معاينة الجدول قبل الحفظ.
class InstallmentPreview extends Equatable {
  final int sequence;
  final DateTime dueDate;
  final num amount;

  const InstallmentPreview({
    required this.sequence,
    required this.dueDate,
    required this.amount,
  });

  @override
  List<Object?> get props => [sequence, dueDate, amount];
}

/// نتيجة الحساب اللي بتتعرض في الملخص وبتتبعت للسيرفر.
class ContractCalculation extends Equatable {
  /// السعر − المقدم (أو المدفوع دلوقتي في الكاش).
  final num remaining;

  /// الباقي بعد الفايدة. في الكاش = [remaining].
  final num remainingWithProfit;

  /// قيمة القسط اللي بتتبعت (`installmentAmount`).
  final num installmentAmount;

  /// القسط الأخير لو القيمة متحددة يدوياً — بياخد الفرق.
  final num? lastInstallmentAmount;

  /// إجمالي العقد = المقدم + مجموع الأقساط.
  final num total;

  final List<InstallmentPreview> schedule;

  const ContractCalculation({
    this.remaining = 0,
    this.remainingWithProfit = 0,
    this.installmentAmount = 0,
    this.lastInstallmentAmount,
    this.total = 0,
    this.schedule = const [],
  });

  /// القسط الأخير طلع بالسالب — السيرفر بيرفض الحالة دي بـ 400.
  bool get hasNegativeLastInstallment =>
      lastInstallmentAmount != null && lastInstallmentAmount! < 0;

  @override
  List<Object?> get props => [
        remaining,
        remainingWithProfit,
        installmentAmount,
        lastInstallmentAmount,
        total,
        schedule,
      ];
}

/// حسابات العقد — نفس معادلات السيرفر:
///
/// ```
/// الباقي        = السعر − المقدم
/// بعد الفايدة   = الباقي × (1 + الفايدة / 100)
/// القسط         = بعد الفايدة ÷ عدد الأقساط (مقرّب لرقمين)
/// الإجمالي      = المقدم + مجموع الأقساط
/// ```
///
/// مثال: 15000 / 3000 / 50% / 12 → 18000 → 1500 للقسط → إجمالي 21000.
abstract final class ContractCalculator {
  const ContractCalculator._();

  /// عقد آجل.
  ///
  /// [customAmount] لو مش `null` = قيمة قسط يدوية: كل الأقساط بالقيمة دي
  /// والأخير بياخد الباقي (ممكن يطلع بالسالب — شوف
  /// [ContractCalculation.hasNegativeLastInstallment]).
  static ContractCalculation deferred({
    required num cashPrice,
    required num downPayment,
    required num profitRate,
    required int installmentsCount,
    required PaymentFrequency frequency,
    required DateTime? firstInstallmentDate,
    num? customAmount,
  }) {
    final remaining = cashPrice - downPayment;
    final withProfit = AppFormat.round2(remaining * (1 + profitRate / 100));

    if (installmentsCount <= 0) {
      return ContractCalculation(
        remaining: remaining,
        remainingWithProfit: withProfit,
        total: downPayment + withProfit,
      );
    }

    final amount = customAmount ?? AppFormat.round2(withProfit / installmentsCount);
    final last = customAmount == null
        ? null
        : AppFormat.round2(withProfit - amount * (installmentsCount - 1));

    final amounts = [
      for (var i = 1; i <= installmentsCount; i++)
        (i == installmentsCount && last != null) ? last : amount,
    ];

    final schedule = firstInstallmentDate == null
        ? const <InstallmentPreview>[]
        : [
            for (var i = 0; i < installmentsCount; i++)
              InstallmentPreview(
                sequence: i + 1,
                dueDate: addMonths(firstInstallmentDate, i * frequency.months),
                amount: amounts[i],
              ),
          ];

    final installmentsTotal = amounts.fold<num>(0, (sum, a) => sum + a);

    return ContractCalculation(
      remaining: remaining,
      remainingWithProfit: withProfit,
      installmentAmount: amount,
      lastInstallmentAmount: last,
      total: AppFormat.round2(downPayment + installmentsTotal),
      schedule: schedule,
    );
  }

  /// عقد كاش: [paidNow] بيتدفع دلوقتي، والباقي قسط واحد من غير فوايد
  /// في [remainderDate].
  static ContractCalculation cash({
    required num cashPrice,
    required num paidNow,
    required DateTime? remainderDate,
  }) {
    final remaining = AppFormat.round2(cashPrice - paidNow);
    final hasRemainder = remaining > 0;

    return ContractCalculation(
      remaining: remaining,
      remainingWithProfit: remaining,
      installmentAmount: hasRemainder ? remaining : 0,
      total: cashPrice,
      schedule: [
        if (hasRemainder && remainderDate != null)
          InstallmentPreview(
            sequence: 1,
            dueDate: remainderDate,
            amount: remaining,
          ),
      ],
    );
  }

  /// بيزوّد [months] شهر، ولو اليوم مش موجود في الشهر الجديد بياخد آخر
  /// يوم فيه (31 يناير + شهر = 28/29 فبراير) — زي `AddMonths` في .NET.
  static DateTime addMonths(DateTime date, int months) {
    final monthIndex = date.month - 1 + months;
    final year = date.year + (monthIndex ~/ 12);
    final month = monthIndex % 12 + 1;
    final lastDay = DateTime(year, month + 1, 0).day;
    final day = date.day > lastDay ? lastDay : date.day;
    return DateTime(year, month, day);
  }
}
