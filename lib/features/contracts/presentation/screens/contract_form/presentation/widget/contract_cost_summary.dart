import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import 'contract_form_controller.dart';
import 'contract_summary_box.dart';

/// العقد المباشر: إجمالي تكلفة الأصناف والربح المتوقع (أحمر لو بخسارة).
///
/// الربح محتاج سعر البيع من خطوة الدفع، فقبلها بيظهر تلميح بدل رقم.
class ContractCostSummary extends StatelessWidget {
  const ContractCostSummary({super.key, required this.controller});

  final ContractFormController controller;

  @override
  Widget build(BuildContext context) {
    final hasPrice = controller.cashPriceValue > 0;
    final profit = controller.expectedProfit;

    return ContractSummaryBox(
      title: 'contracts.cost_and_profit'.tr(),
      icon: Icons.calculate_outlined,
      children: [
        ContractSummaryRow(
          label: 'contracts.total_cost'.tr(),
          value: AppFormat.money(controller.totalCost),
        ),
        ContractSummaryRow(
          label: 'contracts.expected_profit'.tr(),
          value: hasPrice ? AppFormat.money(profit) : '-',
          valueColor: !hasPrice
              ? null
              : (profit < 0 ? AppColors.error : AppColors.success),
        ),
        if (!hasPrice)
          Text(
            'contracts.expected_profit_hint'.tr(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.text9.copyWith(color: AppColors.textSecondary),
          ),
      ],
    );
  }
}
