import 'package:equatable/equatable.dart';

import 'json_num.dart';

/// عنصر في `GET /api/dashboard/charts/profits-last-6-months`.
///
/// الليستة دايماً 6 عناصر من الأقدم للأحدث، وآخر عنصر هو الشهر الحالي.
/// القيمة = ربح العقود غير الملغاة المسجّلة في الشهر، ومش بتنزل تحت الصفر.
///
/// ⚠️ ممكن تختلف عن كارت "ربح الشهر" لأن الحساب مختلف — متعرضهمش كنفس الرقم.
class ProfitMonth extends Equatable {
  /// اسم الشهر بالعربي جاهز للعرض ("يوليو").
  final String month;
  final double profitAmount;

  /// القيمة مختصرة جاهزة ("28.5k").
  final String formattedProfit;

  const ProfitMonth({
    required this.month,
    this.profitAmount = 0,
    this.formattedProfit = '',
  });

  factory ProfitMonth.fromJson(Map<String, dynamic> json) => ProfitMonth(
        month: json['month']?.toString() ?? '',
        profitAmount: JsonNum.toDouble(json['profitAmount']),
        formattedProfit: json['formattedProfit']?.toString() ?? '',
      );

  @override
  List<Object?> get props => [month, profitAmount, formattedProfit];
}
