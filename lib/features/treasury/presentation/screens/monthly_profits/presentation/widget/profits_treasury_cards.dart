import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/monthly_profits_model.dart';
import '../../../../shared/treasury_widgets.dart';
import 'profits_common.dart';

/// صف الكروت: خزنة الأرباح، أرباح الشركة، أرباح المناديب — وعلى كل
/// كارت ℹ️ بالشرح.
///
/// للمندوب أرقام الشركة دايماً 0، فبيظهر له كارت أرباحه بس.
class ProfitsTreasuryCards extends StatelessWidget {
  const ProfitsTreasuryCards({
    super.key,
    required this.treasuries,
    required this.isRepresentative,
  });

  final ProfitsTreasuries treasuries;
  final bool isRepresentative;

  @override
  Widget build(BuildContext context) {
    final cards = [
      if (!isRepresentative) ...[
        _TreasuryCard(
          field: 'treasuries.profitsTreasury',
          label: 'profits.profits_treasury'.tr(),
          icon: Icons.savings_outlined,
          color: AppColors.mainAppColor,
          background: AppColors.mainLight,
          value: treasuries.profitsTreasury,
        ),
        _TreasuryCard(
          field: 'treasuries.companyTotalProfit',
          label: 'profits.company_profits'.tr(),
          icon: Icons.apartment_rounded,
          color: AppColors.info,
          background: AppColors.infoLight,
          value: treasuries.companyTotalProfit,
        ),
      ],
      _TreasuryCard(
        field: 'treasuries.representativesProfitsTotal',
        label: isRepresentative
            ? 'profits.my_profits'.tr()
            : 'profits.representatives_profits'.tr(),
        icon: Icons.groups_2_outlined,
        color: AppColors.accentTeal,
        background: AppColors.tealLight,
        value: treasuries.representativesProfitsTotal,
      ),
    ];

    // نفس الارتفاع للكروت كلها، والارتفاع نفسه من المحتوى.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < cards.length; i++) ...[
            if (i > 0) SizedBox(width: 8.w),
            Expanded(child: cards[i]),
          ],
        ],
      ),
    );
  }
}

class _TreasuryCard extends StatelessWidget {
  const _TreasuryCard({
    required this.field,
    required this.label,
    required this.icon,
    required this.color,
    required this.background,
    required this.value,
  });

  final String field;
  final String label;
  final IconData icon;
  final Color color;
  final Color background;
  final num value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(10.w, 8.h, 4.w, 10.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20.sp, color: color),
              const Spacer(),
              ProfitsInfoButton(
                field: field,
                fallbackTitle: label,
                color: color,
              ),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          SizedBox(height: 4.h),
          Padding(
            padding: EdgeInsetsDirectional.only(end: 6.w),
            child: SignedMoneyText(
              value,
              positiveColor: color,
              style: AppTextTheme.body1Bold,
            ),
          ),
        ],
      ),
    );
  }
}
