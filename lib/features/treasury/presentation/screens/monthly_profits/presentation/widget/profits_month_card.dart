import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/monthly_profits_model.dart';
import '../../../../shared/treasury_widgets.dart';
import 'profits_common.dart';
import 'profits_month_details.dart';

/// كارت شهر بيتفتح ويتقفل: العنوان اسم الشهر وصافي الربح، والشهر الحالي
/// عليه Badge وبيبقى مفتوح. جواه تبويبين: "أرباح المبيعات" و"التوزيع".
///
/// [isTotal] لكارت "إجمالي السنة" (آخر كارت).
class ProfitsMonthCard extends StatelessWidget {
  const ProfitsMonthCard({
    super.key,
    required this.sales,
    required this.distribution,
    required this.isRepresentative,
    this.isTotal = false,
  });

  final MonthSalesProfit sales;
  final MonthProfitDistribution? distribution;
  final bool isRepresentative;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    final title = isTotal ? 'profits.year_total'.tr() : sales.monthName;
    return ProfitsCard(
      highlighted: isTotal,
      padding: EdgeInsets.zero,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: sales.isCurrentMonth,
          tilePadding: EdgeInsetsDirectional.only(start: 12.w, end: 8.w),
          childrenPadding: EdgeInsetsDirectional.fromSTEB(12.w, 0, 12.w, 12.h),
          title: Row(
            children: [
              if (isTotal) ...[
                Icon(
                  Icons.summarize_outlined,
                  size: 18.sp,
                  color: AppColors.mainAppColor,
                ),
                SizedBox(width: 6.w),
              ],
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.body1Bold,
                ),
              ),
              if (sales.isCurrentMonth) ...[
                SizedBox(width: 6.w),
                Flexible(
                  child: AppChip(
                    label: 'profits.current_month'.tr(),
                    color: AppColors.mainAppColor,
                    background: AppColors.mainLight,
                  ),
                ),
              ],
              SizedBox(width: 8.w),
              Expanded(
                child: SignedMoneyText(
                  sales.netProfit,
                  positiveColor: AppColors.success,
                  alignment: AlignmentDirectional.centerEnd,
                  style: AppTextTheme.body2.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          children: [
            ProfitsMonthDetails(
              sales: sales,
              distribution: distribution,
              isRepresentative: isRepresentative,
            ),
          ],
        ),
      ),
    );
  }
}
