import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/monthly_profits_model.dart';
import 'profits_common.dart';
import 'profits_distribution_lists.dart';

/// محتوى كارت الشهر: تبويب "أرباح المبيعات" وتبويب "التوزيع".
///
/// التبويبات معمولة يدوي (مش `TabBarView`) عشان الارتفاع يبقى من المحتوى.
class ProfitsMonthDetails extends StatefulWidget {
  const ProfitsMonthDetails({
    super.key,
    required this.sales,
    required this.distribution,
    required this.isRepresentative,
  });

  final MonthSalesProfit sales;
  final MonthProfitDistribution? distribution;
  final bool isRepresentative;

  @override
  State<ProfitsMonthDetails> createState() => _ProfitsMonthDetailsState();
}

class _ProfitsMonthDetailsState extends State<ProfitsMonthDetails> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TabSwitch(
          selected: _tab,
          labels: ['profits.tab_sales'.tr(), 'profits.tab_distribution'.tr()],
          onChanged: (i) => setState(() => _tab = i),
        ),
        SizedBox(height: 8.h),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: AlignmentDirectional.topCenter,
          child: _tab == 0
              ? _SalesTab(sales: widget.sales)
              : _DistributionTab(
                  distribution: widget.distribution,
                  isRepresentative: widget.isRepresentative,
                ),
        ),
      ],
    );
  }
}

class _TabSwitch extends StatelessWidget {
  const _TabSwitch({
    required this.selected,
    required this.labels,
    required this.onChanged,
  });

  final int selected;
  final List<String> labels;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(3.r),
      decoration: BoxDecoration(
        color: AppColors.bgTertiary,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: InkWell(
                onTap: () => onChanged(i),
                borderRadius: BorderRadius.circular(8.r),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: EdgeInsets.symmetric(vertical: 7.h, horizontal: 4.w),
                  decoration: BoxDecoration(
                    color: i == selected
                        ? AppColors.bgSecondary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    labels[i],
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.caption.copyWith(
                      fontWeight: FontWeight.w700,
                      color: i == selected
                          ? AppColors.mainAppColor
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SalesTab extends StatelessWidget {
  const _SalesTab({required this.sales});

  final MonthSalesProfit sales;

  @override
  Widget build(BuildContext context) {
    final s = sales;
    return Column(
      children: [
        ProfitsValueRow(
          label: 'profits.sales.cash_profit'.tr(),
          value: s.cashProfit,
        ),
        ProfitsValueRow(
          label: 'profits.sales.installment_profit'.tr(),
          value: s.installmentProfit,
        ),
        ProfitsValueRow(
          label: 'profits.sales.sales_profit'.tr(),
          value: s.salesProfit,
          bold: true,
        ),
        const Divider(),
        ProfitsValueRow(
          label: 'profits.sales.collected_profit'.tr(),
          value: s.collectedProfit,
        ),
        ProfitsValueRow(
          label: 'profits.sales.collected_from_installments'.tr(),
          value: s.collectedFromInstallments,
        ),
        ProfitsValueRow(
          label: 'profits.sales.collected_from_cash_sales'.tr(),
          value: s.collectedFromCashSales,
        ),
        ProfitsValueRow(
          label: 'profits.sales.direct_revenues'.tr(),
          value: s.directRevenues,
        ),
        ProfitsValueRow(
          label: 'profits.sales.expenses'.tr(),
          value: s.expenses,
          positiveColor: AppColors.error,
        ),
        const Divider(),
        ProfitsValueRow(
          label: 'profits.net_profit'.tr(),
          value: s.netProfit,
          positiveColor: AppColors.success,
          bold: true,
        ),
      ],
    );
  }
}

class _DistributionTab extends StatelessWidget {
  const _DistributionTab({
    required this.distribution,
    required this.isRepresentative,
  });

  final MonthProfitDistribution? distribution;
  final bool isRepresentative;

  @override
  Widget build(BuildContext context) {
    final d = distribution ?? const MonthProfitDistribution();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ProfitsValueRow(
          label: 'profits.net_profit'.tr(),
          value: d.netProfit,
          positiveColor: AppColors.success,
          bold: true,
        ),
        ProfitsValueRow(
          label: 'profits.dist.distributed_profit'.tr(),
          value: d.distributedProfit,
        ),
        // أرقام الشركة والمساهمين دايماً 0 للمندوب.
        if (!isRepresentative) ...[
          ProfitsValueRow(
            label: 'profits.dist.shareholders_pool'.tr(),
            value: d.shareholdersPool,
          ),
          ProfitsValueRow(
            label: 'profits.dist.company_profit'.tr(),
            value: d.companyProfit,
          ),
          ProfitsValueRow(
            label: 'profits.dist.shareholders_profit'.tr(),
            value: d.shareholdersProfit,
          ),
        ],
        ProfitsValueRow(
          label: 'profits.dist.representatives_profit'.tr(),
          value: d.representativesProfit,
        ),
        ProfitsRepresentativesList(representatives: d.representatives),
        if (!isRepresentative)
          ProfitsShareholdersList(shareholders: d.shareholders),
      ],
    );
  }
}
