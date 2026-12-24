import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/monthly_profits_model.dart';
import '../../../../shared/treasury_widgets.dart';
import 'profits_common.dart';

/// مناديب توزيع الشهر: المستحق (earned) وتفاصيله والمصروف فعلاً.
class ProfitsRepresentativesList extends StatelessWidget {
  const ProfitsRepresentativesList({super.key, required this.representatives});

  final List<RepresentativeMonthProfit> representatives;

  @override
  Widget build(BuildContext context) {
    if (representatives.isEmpty) return const SizedBox.shrink();
    return _ListGroup(
      title: 'profits.dist.representatives'.tr(),
      children: [
        for (final r in representatives)
          _PersonCard(
            name: r.representativeId == 0 && r.representativeName.isEmpty
                ? 'treasury_common.management'.tr()
                : r.representativeName,
            headline: r.earned,
            headlineLabel: 'profits.rep.earned'.tr(),
            rows: [
              ('profits.rep.from_contracts'.tr(), r.fromContracts),
              ('profits.rep.from_revenues'.tr(), r.fromRevenues),
              ('profits.rep.from_expenses'.tr(), r.fromExpenses),
              ('profits.rep.amount'.tr(), r.amount),
            ],
          ),
      ],
    );
  }
}

/// مساهمين توزيع الشهر: حصته من الوعاء، وحصة الشركة، وصافي حصته.
class ProfitsShareholdersList extends StatelessWidget {
  const ProfitsShareholdersList({super.key, required this.shareholders});

  final List<ShareholderMonthProfit> shareholders;

  @override
  Widget build(BuildContext context) {
    if (shareholders.isEmpty) return const SizedBox.shrink();
    return _ListGroup(
      title: 'profits.dist.shareholders'.tr(),
      children: [
        for (final s in shareholders)
          _PersonCard(
            name: s.shareholderName,
            headline: s.shareholderShare,
            headlineLabel: 'profits.shareholder_share'.tr(),
            rows: [
              (
                'profits.sh.pool_share'.tr(
                  namedArgs: {
                    'percent': AppFormat.percent(s.contributionPercentage),
                  },
                ),
                s.poolShare,
              ),
              (
                'profits.company_share_percent'.tr(
                  namedArgs: {
                    'percent': AppFormat.percent(s.companyPercentage),
                  },
                ),
                s.companyShare,
              ),
            ],
          ),
      ],
    );
  }
}

class _ListGroup extends StatelessWidget {
  const _ListGroup({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.w700),
          ),
          for (final child in children) ...[SizedBox(height: 6.h), child],
        ],
      ),
    );
  }
}

class _PersonCard extends StatelessWidget {
  const _PersonCard({
    required this.name,
    required this.headline,
    required this.headlineLabel,
    required this.rows,
  });

  final String name;
  final num headline;
  final String headlineLabel;
  final List<(String, num)> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.bgPrimary,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.body2.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      headlineLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.caption.copyWith(fontSize: 10.sp),
                    ),
                    SignedMoneyText(
                      headline,
                      alignment: AlignmentDirectional.centerEnd,
                      style: AppTextTheme.body2.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Divider(height: 10.h),
          for (final (label, value) in rows)
            ProfitsValueRow(label: label, value: value),
        ],
      ),
    );
  }
}
