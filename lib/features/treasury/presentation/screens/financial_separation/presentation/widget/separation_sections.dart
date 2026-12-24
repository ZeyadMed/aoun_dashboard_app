import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/financial_separation_model.dart';
import '../../../../shared/treasury_widgets.dart';
import 'separation_section.dart';

/// مبلغ على نهاية السطر، أحمر لو سالب.
Widget _money(num value, {Color? positive}) =>
    SignedMoneyText(
      value,
      positiveColor: positive ?? AppColors.textPrimary,
      alignment: AlignmentDirectional.centerEnd,
      style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.w700),
    );

/// الأصول (أخضر): الخزن، المديونيات، المخزون، والحسابات الفرعية.
class SeparationAssetsSection extends StatelessWidget {
  const SeparationAssetsSection({super.key, required this.data});

  final FinancialSeparation data;

  @override
  Widget build(BuildContext context) {
    final repDue = data.representativesSubAccountsDue;
    // موجب: المندوب عليه فلوس. سالب: الشركة عليها فلوس للمندوب.
    final repDueHint = repDue > 0
        ? 'separation.rep_due_positive'.tr()
        : repDue < 0
        ? 'separation.rep_due_negative'.tr()
        : 'separation.rep_due_hint'.tr();

    return SeparationSection(
      title: 'separation.assets'.tr(),
      icon: Icons.trending_up_rounded,
      color: AppColors.success,
      background: AppColors.successLight,
      children: [
        SeparationRow(
          icon: Icons.account_balance_wallet_outlined,
          label: 'separation.treasury'.tr(),
          hint: 'separation.treasury_hint'.tr(),
          value: _money(data.treasury),
        ),
        SeparationRow(
          icon: Icons.receipt_long_outlined,
          label: 'separation.receivables'.tr(),
          hint: 'separation.receivables_hint'.tr(),
          value: _money(data.receivables),
        ),
        SeparationRow(
          icon: Icons.inventory_2_outlined,
          label: 'separation.inventory'.tr(),
          hint: 'separation.inventory_hint'.tr(),
          value: _money(data.inventoryValue),
        ),
        SeparationRow(
          icon: Icons.apartment_rounded,
          label: 'separation.company_sub_accounts'.tr(),
          value: _money(data.companySubAccountsBalance),
        ),
        SeparationRow(
          icon: Icons.badge_outlined,
          label: 'separation.representatives_sub_accounts'.tr(),
          hint: repDueHint,
          hintColor: repDue == 0 ? null : treasurySignedColor(repDue),
          value: _money(repDue, positive: AppColors.success),
        ),
        SeparationRow(
          icon: Icons.account_tree_outlined,
          label: 'separation.net_sub_accounts'.tr(),
          value: _money(data.netSubAccountsBalance),
          bold: true,
        ),
      ],
    );
  }
}

/// الالتزامات (أحمر): الموردين، ومستحقات المساهمين.
class SeparationLiabilitiesSection extends StatelessWidget {
  const SeparationLiabilitiesSection({super.key, required this.data});

  final FinancialSeparation data;

  @override
  Widget build(BuildContext context) {
    return SeparationSection(
      title: 'separation.liabilities'.tr(),
      icon: Icons.trending_down_rounded,
      color: AppColors.error,
      background: AppColors.errorLight,
      children: [
        SeparationRow(
          icon: Icons.local_shipping_outlined,
          label: 'separation.payables'.tr(),
          hint: 'separation.payables_hint'.tr(),
          value: _money(data.payables),
        ),
        SeparationRow(
          icon: Icons.pie_chart_outline_rounded,
          label: 'separation.shareholders_due'.tr(),
          hint: 'separation.shareholders_due_hint'.tr(),
          value: _money(data.shareholdersDue),
        ),
      ],
    );
  }
}

/// رأس المال: إجمالي رأس المال، ورصيد الشركة، وعدد المساهمين.
class SeparationCapitalSection extends StatelessWidget {
  const SeparationCapitalSection({super.key, required this.data});

  final FinancialSeparation data;

  @override
  Widget build(BuildContext context) {
    return SeparationSection(
      title: 'separation.capital'.tr(),
      icon: Icons.savings_outlined,
      color: AppColors.mainAppColor,
      background: AppColors.mainLight,
      children: [
        SeparationRow(
          icon: Icons.account_balance_outlined,
          label: 'separation.total_capital'.tr(),
          value: _money(data.totalShareholdersCapital),
        ),
        SeparationRow(
          icon: Icons.business_center_outlined,
          label: 'separation.company_balance'.tr(),
          value: _money(data.companyBalance),
        ),
        SeparationRow(
          icon: Icons.groups_2_outlined,
          label: 'separation.shareholders_count'.tr(),
          value: Text(
            AppFormat.integer(data.totalShareholdersCount),
            maxLines: 1,
            textAlign: TextAlign.end,
            style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
