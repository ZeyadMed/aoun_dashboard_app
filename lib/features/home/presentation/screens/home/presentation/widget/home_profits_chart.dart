import 'dart:math' as math;

// `easy_localization` بتصدّر `TextDirection` بتاعة intl، وإحنا عايزين بتاعة Flutter.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/profit_month_model.dart';
import '../logic/home_blocs.dart';
import 'home_section_frame.dart';

/// القسم 2: رسم أعمدة لأرباح آخر 6 شهور.
///
/// بـ `fl_chart`. **اتجاه الرسم في RTL**: `fl_chart` مش بيقلب الاتجاه
/// لوحده، فالليستة بتتعكس — الشهر الحالي على الشمال والأقدم على اليمين
/// (القراية من اليمين للشمال = من الأقدم للأحدث). أي رسم تاني في التطبيق
/// لازم يمشي على نفس الاتجاه.
///
/// ⚠️ الرقم ده ممكن يختلف عن كارت "ربح الشهر" — الحساب مختلف.
class HomeProfitsChartSection extends StatelessWidget {
  const HomeProfitsChartSection({super.key});

  @override
  Widget build(BuildContext context) {
    return HomeSectionBuilder<HomeProfitsChartBloc, List<ProfitMonth>>(
      header: HomeSectionHeader(
        title: 'home.chart.title'.tr(),
        subtitle: 'home.chart.subtitle'.tr(),
      ),
      loading: const HomeShimmerBox(height: 220),
      builder: (context, months) => HomeCard(
        child: months.isEmpty
            ? HomeSectionEmpty(
                icon: Icons.bar_chart,
                title: 'home.chart.empty'.tr(),
              )
            : _ProfitsBarChart(months: months),
      ),
    );
  }
}

class _ProfitsBarChart extends StatelessWidget {
  const _ProfitsBarChart({required this.months});

  final List<ProfitMonth> months;

  @override
  Widget build(BuildContext context) {
    // x = 0 هو الشهر الحالي (على الشمال) — شوف الملاحظة فوق.
    final ordered = months.reversed.toList();
    final maxValue =
        ordered.map((m) => m.profitAmount).fold<double>(0, math.max);
    // مساحة فوق أعلى عمود للقيمة المختصرة.
    final maxY = maxValue <= 0 ? 1.0 : maxValue * 1.2;
    const current = 0;

    // الارتفاعات المحجوزة للعناوين محسوبة من مقاس الخط (`.sp`) مش `.r`،
    // لأن على التابلت `.sp` بيكبر أسرع بكتير من `.r`.
    final valueStyle = AppTextTheme.caption.copyWith(fontSize: 10.sp);
    final monthStyle = AppTextTheme.caption.copyWith(fontSize: 10.sp);
    final soFarStyle = AppTextTheme.caption.copyWith(fontSize: 9.sp);
    final topReserved = _lineHeight(context, valueStyle) + 4;
    final bottomReserved =
        _lineHeight(context, monthStyle) + _lineHeight(context, soFarStyle) + 8;

    Color barColor(int x) => x == current
        ? AppColors.mainAppColor
        : AppColors.mainAppColor.withValues(alpha: 0.35);

    return Directionality(
      // الرسم نفسه LTR عشان الترتيب يبقى ثابت ومحسوب.
      textDirection: TextDirection.ltr,
      child: SizedBox(
        height: 160.r + topReserved + bottomReserved,
        child: BarChart(
          BarChartData(
            maxY: maxY,
            minY: 0,
            alignment: BarChartAlignment.spaceAround,
            borderData: FlBorderData(show: false),
            gridData: FlGridData(
              drawVerticalLine: false,
              horizontalInterval: maxY / 4,
              getDrawingHorizontalLine: (_) => const FlLine(
                color: AppColors.border,
                strokeWidth: 1,
                dashArray: [4, 4],
              ),
            ),
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipColor: (_) => AppColors.textPrimary,
                tooltipBorderRadius: BorderRadius.circular(8.r),
                fitInsideHorizontally: true,
                fitInsideVertically: true,
                getTooltipItem: (group, _, rod, _) => BarTooltipItem(
                  '${ordered[group.x].month}\n${AppFormat.money(rod.toY)}',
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
              // القيمة المختصرة (`formattedProfit`) فوق كل عمود.
              topTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: topReserved,
                  getTitlesWidget: (value, meta) {
                    final x = value.toInt();
                    if (x < 0 || x >= ordered.length) {
                      return const SizedBox.shrink();
                    }
                    return SideTitleWidget(
                      meta: meta,
                      space: 2,
                      child: Text(
                        ordered[x].formattedProfit,
                        style: AppTextTheme.caption.copyWith(
                          fontSize: 10.sp,
                          fontWeight:
                              x == current ? FontWeight.bold : FontWeight.w500,
                          color: x == current
                              ? AppColors.mainAppColor
                              : AppColors.textSecondary,
                        ),
                      ),
                    );
                  },
                ),
              ),
              // اسم الشهر، و"حتى الآن" تحت الشهر الحالي.
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: bottomReserved,
                  getTitlesWidget: (value, meta) {
                    final x = value.toInt();
                    if (x < 0 || x >= ordered.length) {
                      return const SizedBox.shrink();
                    }
                    return SideTitleWidget(
                      meta: meta,
                      space: 6,
                      child: _MonthLabel(
                        month: ordered[x].month,
                        isCurrent: x == current,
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
                      toY: ordered[x].profitAmount,
                      color: barColor(x),
                      width: 18.r,
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(6.r)),
                      backDrawRodData: BackgroundBarChartRodData(
                        show: true,
                        toY: maxY,
                        color: AppColors.bgTertiary.withValues(alpha: 0.5),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          duration: const Duration(milliseconds: 400),
        ),
      ),
    );
  }
}

/// ارتفاع سطر واحد بالستايل ده (بنفس مقاييس الخط الحقيقية).
double _lineHeight(BuildContext context, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: 'أ', style: style),
    textDirection: TextDirection.rtl,
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final height = painter.height;
  painter.dispose();
  return height;
}

/// اسم الشهر تحت العمود، و"حتى الآن" تحت الشهر الحالي.
class _MonthLabel extends StatelessWidget {
  const _MonthLabel({required this.month, required this.isCurrent});

  final String month;
  final bool isCurrent;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          month,
          maxLines: 1,
          textDirection: TextDirection.rtl,
          style: AppTextTheme.caption.copyWith(
            fontSize: 10.sp,
            fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
            color: isCurrent ? AppColors.textPrimary : AppColors.textSecondary,
          ),
        ),
        if (isCurrent)
          Text(
            'home.chart.so_far'.tr(),
            maxLines: 1,
            textDirection: TextDirection.rtl,
            style: AppTextTheme.caption.copyWith(
              fontSize: 9.sp,
              color: AppColors.mainAppColor,
            ),
          ),
      ],
    );
  }
}
