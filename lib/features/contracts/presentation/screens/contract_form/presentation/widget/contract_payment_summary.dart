import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../data/contract_calculator.dart';
import 'contract_form_controller.dart';
import 'contract_summary_box.dart';

/// الملخص المالي اللايف — بيتحدّث مع كل رقم بيتكتب.
class ContractPaymentSummary extends StatelessWidget {
  const ContractPaymentSummary({super.key, required this.controller});

  final ContractFormController controller;

  @override
  Widget build(BuildContext context) {
    final calc = controller.calculation;

    return ContractSummaryBox(
      title: 'contracts.summary'.tr(),
      icon: Icons.summarize_outlined,
      children: controller.paymentType.isCash
          ? _cashRows(calc)
          : _deferredRows(calc),
    );
  }

  List<Widget> _deferredRows(ContractCalculation calc) {
    final rate = controller.profitRateValue;

    return [
      ContractSummaryRow(
        label: 'contracts.cash_price'.tr(),
        value: AppFormat.money(controller.cashPriceValue),
      ),
      ContractSummaryRow(
        label: 'contracts.down_payment'.tr(),
        value: AppFormat.money(controller.downPaymentValue),
      ),
      ContractSummaryRow(
        label: 'contracts.remaining'.tr(),
        value: AppFormat.money(calc.remaining),
      ),
      ContractSummaryRow(
        label: 'contracts.profit_amount'
            .tr(namedArgs: {'rate': AppFormat.percent(rate)}),
        value: AppFormat.money(calc.remainingWithProfit - calc.remaining),
      ),
      ContractSummaryRow(
        label: 'contracts.remaining_with_profit'.tr(),
        value: AppFormat.money(calc.remainingWithProfit),
      ),
      ContractSummaryRow(
        label: 'contracts.installment'.tr(),
        value: installmentPlanText(calc, controller.installmentsCountValue),
        valueColor: calc.hasNegativeLastInstallment ? AppColors.error : null,
      ),
      const Divider(height: 1, color: AppColors.borderDark),
      ContractSummaryRow(
        label: 'contracts.total'.tr(),
        value: AppFormat.money(calc.total),
        emphasized: true,
      ),
    ];
  }

  List<Widget> _cashRows(ContractCalculation calc) {
    final hasRemainder = calc.remaining > 0;

    return [
      ContractSummaryRow(
        label: 'contracts.price'.tr(),
        value: AppFormat.money(controller.cashPriceValue),
      ),
      ContractSummaryRow(
        label: 'contracts.paid_now'.tr(),
        value: AppFormat.money(controller.paidNowValue),
      ),
      ContractSummaryRow(
        label: 'contracts.remaining'.tr(),
        value: hasRemainder
            ? AppFormat.money(calc.remaining)
            : 'contracts.fully_paid'.tr(),
        valueColor: hasRemainder ? AppColors.warning : AppColors.success,
      ),
      if (hasRemainder)
        ContractSummaryRow(
          label: 'contracts.remainder_date'.tr(),
          value: AppFormat.date(controller.remainderDate),
        ),
      const Divider(height: 1, color: AppColors.borderDark),
      ContractSummaryRow(
        label: 'contracts.total'.tr(),
        value: AppFormat.money(calc.total),
        emphasized: true,
      ),
    ];
  }
}

/// "12 × 1,500 ج.م"، ولو القيمة يدوية "11 × 1,600 ج.م + آخر قسط 400 ج.م".
String installmentPlanText(ContractCalculation calc, int count) {
  if (count <= 0) return '-';

  final last = calc.lastInstallmentAmount;
  if (last == null || count == 1) {
    // قسط واحد بقيمة يدوية = هو نفسه الأخير اللي واخد الباقي كله.
    return 'contracts.installment_equal'.tr(
      namedArgs: {
        'n': '$count',
        'amount': AppFormat.money(last ?? calc.installmentAmount),
      },
    );
  }

  return 'contracts.installment_custom'.tr(
    namedArgs: {
      'n': '${count - 1}',
      'amount': AppFormat.money(calc.installmentAmount),
      'last': AppFormat.money(last),
    },
  );
}
