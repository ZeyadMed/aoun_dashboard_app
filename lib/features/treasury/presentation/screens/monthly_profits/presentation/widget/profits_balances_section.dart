import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/monthly_profits_model.dart';
import 'profits_common.dart';

/// للأدمن: تفاصيل خزنة الأرباح، وأرصدة المناديب والمساهمين — كل واحدة
/// بتتفتح وتتقفل.
class ProfitsBalancesSection extends StatelessWidget {
  const ProfitsBalancesSection({super.key, required this.treasuries});

  final ProfitsTreasuries treasuries;

  @override
  Widget build(BuildContext context) {
    final t = treasuries;
    return Column(
      children: [
        _ExpandableGroup(
          icon: Icons.account_tree_outlined,
          title: 'profits.treasury_details'.tr(),
          children: [
            _ExplainedRow(
              field: 'treasuries.companyProfitsTreasury',
              label: 'profits.company_profits_treasury'.tr(),
              value: t.companyProfitsTreasury,
            ),
            _ExplainedRow(
              field: 'treasuries.companyPendingShare',
              label: 'profits.company_pending_share'.tr(),
              value: t.companyPendingShare,
            ),
            _ExplainedRow(
              field: 'treasuries.companyOwnPendingProfit',
              label: 'profits.company_own_pending_profit'.tr(),
              value: t.companyOwnPendingProfit,
            ),
            _ExplainedRow(
              field: 'treasuries.shareholdersPendingShare',
              label: 'profits.shareholders_pending_share'.tr(),
              value: t.shareholdersPendingShare,
            ),
          ],
        ),
        if (t.representatives.isNotEmpty) ...[
          SizedBox(height: 8.h),
          _ExpandableGroup(
            icon: Icons.groups_2_outlined,
            title: 'profits.representatives_balances'.tr(),
            count: t.representatives.length,
            children: [
              for (final r in t.representatives)
                ProfitsValueRow(
                  label: r.representativeId == 0 && r.representativeName.isEmpty
                      ? 'treasury_common.management'.tr()
                      : r.representativeName,
                  value: r.amount,
                ),
            ],
          ),
        ],
        if (t.shareholders.isNotEmpty) ...[
          SizedBox(height: 8.h),
          _ExpandableGroup(
            icon: Icons.pie_chart_outline_rounded,
            title: 'profits.shareholders_balances'.tr(),
            count: t.shareholders.length,
            children: [
              for (var i = 0; i < t.shareholders.length; i++) ...[
                if (i > 0) Divider(height: 12.h),
                _ShareholderBalance(shareholder: t.shareholders[i]),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _ExpandableGroup extends StatelessWidget {
  const _ExpandableGroup({
    required this.icon,
    required this.title,
    required this.children,
    this.count,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;
  final int? count;

  @override
  Widget build(BuildContext context) {
    return ProfitsCard(
      padding: EdgeInsets.zero,
      child: Theme(
        // من غير الخطوط اللي ExpansionTile بيرسمها فوق وتحت.
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: EdgeInsets.symmetric(horizontal: 12.w),
          childrenPadding: EdgeInsetsDirectional.fromSTEB(12.w, 0, 12.w, 10.h),
          leading: Icon(icon, size: 20.sp, color: AppColors.mainAppColor),
          title: Text(
            count == null ? title : '$title (${AppFormat.integer(count)})',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.w700),
          ),
          children: children,
        ),
      ),
    );
  }
}

/// سطر مبلغ وجنبه ℹ️ بشرح الحقل.
class _ExplainedRow extends StatelessWidget {
  const _ExplainedRow({
    required this.field,
    required this.label,
    required this.value,
  });

  final String field;
  final String label;
  final num value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ProfitsValueRow(label: label, value: value),
        ),
        ProfitsInfoButton(field: field, fallbackTitle: label),
      ],
    );
  }
}

class _ShareholderBalance extends StatelessWidget {
  const _ShareholderBalance({required this.shareholder});

  final ShareholderProfit shareholder;

  @override
  Widget build(BuildContext context) {
    final s = shareholder;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.shareholderName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.w700),
        ),
        ProfitsValueRow(
          label: 'profits.accrued_profit'.tr(),
          value: s.accruedProfit,
        ),
        ProfitsValueRow(
          label: 'profits.company_share_percent'.tr(
            namedArgs: {'percent': AppFormat.percent(s.companyPercentage)},
          ),
          value: s.companyShare,
        ),
        ProfitsValueRow(
          label: 'profits.shareholder_share'.tr(),
          value: s.shareholderShare,
          bold: true,
        ),
      ],
    );
  }
}
