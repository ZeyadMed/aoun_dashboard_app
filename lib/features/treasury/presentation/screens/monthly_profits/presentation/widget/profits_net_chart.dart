import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/monthly_profits_model.dart';
import 'profits_common.dart';

/// رسم أعمدة لصافي الربح في كل شهر.
///
/// زي `HomeProfitsChartSection`: الرسم LTR والليستة معكوسة، فالأحدث على
/// الشمال والأقدم على اليمين. تحت كل عمود رقم الشهر (12 اسم مش هيكفوا على
/// الموبايل الصغير)، والاسم والقيمة الكاملة في الـ tooltip. السالب تحت
/// الصفر بالأحمر.
class ProfitsNetChart extends StatelessWidget {
  const ProfitsNetChart({super.key, required this.months});

  final List<MonthSalesProfit> months;

  @override
  Widget build(BuildContext context) {
    final ordered = months.reversed.toList();
    final values = ordered.map((m) => m.netProfit.toDouble());
    final maxValue = values.fold<double>(0, math.max);
    final minValue = values.fold<double>(0, math.min);
    final maxY = maxValue <= 0 ? (minValue < 0 ? 0.0 : 1.0) : maxValue * 1.15;
    final minY = minValue < 0 ? minValue * 1.15 : 0.0;
    final interval = (maxY - minY) / 4;

    // الارتفاع المحجوز من مقاس الخط (`.sp`) مش `.r` — شوف CLAUDE.md §3.1.
    final labelStyle = AppTextTheme.caption.copyWith(fontSize: 10.sp);
    final bottomReserved = 10.sp * 1.6 + 8;

    Color barColor(MonthSalesProfit m) {
      final base = m.netProfit < 0 ? AppColors.error : AppColors.mainAppColor;
      return m.isCurrentMonth ? base : base.withValues(alpha: 0.4);
    }

    return ProfitsCard(
      padding: EdgeInsetsDirectional.fromSTEB(8.w, 16.h, 8.w, 8.h),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          height: 170.r + bottomReserved,
          child: BarChart(
            BarChartData(
              maxY: maxY,
              minY: minY,
              alignment: BarChartAlignment.spaceAround,
              borderData: FlBorderData(show: false),
              gridData: FlGridData(
                drawVerticalLine: false,
                horizontalInterval: interval <= 0 ? 1 : interval,
                getDrawingHorizontalLine: (value) => FlLine(
                  color: value == 0 ? AppColors.borderDark : AppColors.border,
                  strokeWidth: 1,
                  dashArray: value == 0 ? null : const [4, 4],
                ),
              ),
              barTouchData: BarTouchData(
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) => AppColors.textPrimary,
                  tooltipBorderRadius: BorderRadius.circular(8.r),
                  fitInsideHorizontally: true,
                  fitInsideVertically: true,
                  getTooltipItem: (group, _, rod, _) => BarTooltipItem(
                    '${ordered[group.x].monthName}\n'
                    '${AppFormat.money(ordered[group.x].netProfit)}',
                    AppTextTheme.caption.copyWith(
                      color: AppColors.whiteColor,
                      fontWeight: FontWeight.w600,
                    ),
                    textDirection: TextDirection.rtl,
                  ),
                ),
              ),
              titlesData: FlTitlesData(
                leftTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                topTitles: const AxisTitles(),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: bottomReserved,
                    getTitlesWidget: (value, meta) {
                      final x = value.toInt();
                      if (x < 0 || x >= ordered.length) {
                        return const SizedBox.shrink();
                      }
                      final m = ordered[x];
                      return SideTitleWidget(
                        meta: meta,
                        space: 6,
                        child: Text(
                          AppFormat.integer(m.month),
                          maxLines: 1,
                          style: labelStyle.copyWith(
                            fontWeight: m.isCurrentMonth
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: m.isCurrentMonth
                                ? AppColors.mainAppColor
                                : AppColors.textSecondary,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barGroups: [
                for (var x = 0; x < ordered.length; x++)
                  BarChartGroupData(
                    x: x,
                    barRods: [
                      BarChartRodData(
                        toY: ordered[x].netProfit.toDouble(),
                        color: barColor(ordered[x]),
                        width: 12.r,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ],
                  ),
              ],
            ),
            duration: const Duration(milliseconds: 400),
          ),
        ),
      ),
    );
  }
}
