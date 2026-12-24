import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/lookup_models.dart';
import '../../../../shared/contract_form_validators.dart';
import '../../../../shared/fields_row.dart';
import '../../../../shared/picker_fields.dart';
import 'contract_cost_summary.dart';
import 'contract_form_controller.dart';
import 'contract_payment_summary.dart';
import 'contract_schedule_preview.dart';

/// الخطوة 3: الدفع، وتحته الملخص اللايف وجدول الأقساط.
///
/// الآجل: مقدم اختياري + أقساط بفايدة. الكاش: السعر بيتدفع دلوقتي (كله
/// أو جزء)، والباقي قسط واحد من غير فوايد.
class ContractPaymentStep extends StatelessWidget {
  const ContractPaymentStep({super.key, required this.controller});

  final ContractFormController controller;

  @override
  Widget build(BuildContext context) {
    final isCash = controller.paymentType.isCash;
    final calc = controller.calculation;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14.h,
      children: [
        if (isCash)
          _CashSection(controller: controller)
        else
          _DeferredSection(controller: controller),
        ContractPaymentSummary(controller: controller),
        if (controller.isDirect) ContractCostSummary(controller: controller),
        if (!isCash)
          ContractSchedulePreview(
            schedule: calc.schedule,
            highlightLast: calc.lastInstallmentAmount != null,
          ),
      ],
    );
  }
}

class _DeferredSection extends StatelessWidget {
  const _DeferredSection({required this.controller});

  final ContractFormController controller;

  String? _validateDown(String? value) {
    final error = ContractFormValidators.nonNegative(value);
    if (error != null) return error;

    final price = controller.cashPriceValue;
    final down = AppFormat.parseNumber(value) ?? 0;
    return price > 0 && down >= price
        ? 'contracts.validation.down_exceeds_price'.tr()
        : null;
  }

  String? _validateCustomAmount(String? value) {
    final error = ContractFormValidators.positive(value);
    if (error != null) return error;

    return controller.calculation.hasNegativeLastInstallment
        ? 'contracts.validation.negative_last_installment'.tr()
        : null;
  }

  @override
  Widget build(BuildContext context) {
    final hasDown = controller.downPaymentValue > 0;

    return AppFormSection(
      title: 'contracts.section_deferred'.tr(),
      icon: Icons.calendar_month_outlined,
      children: [
        _PriceField(controller: controller, label: 'contracts.cash_price'),
        FieldsRow(
          children: [
            AppFormField(
              label: 'contracts.down_payment',
              controller: controller.downPayment,
              required: true,
              validator: _validateDown,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: AppInputFormatters.decimal(),
            ),
            AppFormField(
              label: 'contracts.profit_rate',
              controller: controller.profitRate,
              required: true,
              validator: ContractFormValidators.nonNegative,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: AppInputFormatters.decimal(),
              prefixIcon: Icons.percent,
            ),
          ],
        ),
        AppFormField(
          label: 'contracts.installments_count',
          controller: controller.installmentsCount,
          required: true,
          validator: ContractFormValidators.positiveInt,
          keyboardType: TextInputType.number,
          inputFormatters: AppInputFormatters.integer(maxLength: 3),
        ),
        _FrequencyChips(
          value: controller.frequency,
          onChanged: controller.setFrequency,
        ),
        DatePickerField(
          label: 'contracts.first_installment',
          value: controller.firstInstallmentDate,
          required: true,
          firstDate: controller.saleDate,
          validator: (date) =>
              ContractFormValidators.notBefore(date, controller.saleDate),
          onChanged: controller.setFirstInstallmentDate,
        ),
        _CustomAmountSwitch(
          value: controller.isCustomAmount,
          onChanged: controller.setCustomAmount,
        ),
        if (controller.isCustomAmount)
          AppFormField(
            label: 'contracts.custom_amount',
            controller: controller.customAmount,
            required: true,
            validator: _validateCustomAmount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: AppInputFormatters.decimal(),
            helperText: 'contracts.custom_amount_hint'.tr(),
          ),
        LookupPickerField(
          label: 'contracts.treasury',
          type: LookupType.treasuries,
          icon: Icons.account_balance_outlined,
          selectedId: controller.treasuryId,
          // الخزنة بتستلم المقدم، فمطلوبة بس لو فيه مقدم.
          required: hasDown,
          allowNone: !hasDown,
          helperText: 'contracts.treasury_down_hint'.tr(),
          onSelected: (treasury) => controller.setTreasury(treasury?.id),
        ),
      ],
    );
  }
}

class _CashSection extends StatelessWidget {
  const _CashSection({required this.controller});

  final ContractFormController controller;

  String? _validatePaidNow(String? value) =>
      ContractFormValidators.nonNegative(value) ??
      ContractFormValidators.atMost(
        value,
        controller.cashPriceValue,
        'contracts.validation.paid_exceeds_price'.tr(),
      );

  @override
  Widget build(BuildContext context) {
    final remaining = controller.calculation.remaining;

    return AppFormSection(
      title: 'contracts.section_cash'.tr(),
      icon: Icons.payments_outlined,
      children: [
        _PriceField(controller: controller, label: 'contracts.price'),
        AppFormField(
          label: 'contracts.paid_now',
          controller: controller.paidNow,
          required: true,
          validator: _validatePaidNow,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: AppInputFormatters.decimal(),
          onChanged: (_) => controller.markPaidNowEdited(),
          helperText: 'contracts.paid_now_hint'.tr(),
        ),
        if (remaining > 0) ...[
          _RemainderNote(amount: remaining),
          DatePickerField(
            label: 'contracts.remainder_date',
            value: controller.remainderDate,
            required: true,
            firstDate: controller.saleDate,
            validator: (date) =>
                ContractFormValidators.notBefore(date, controller.saleDate),
            onChanged: controller.setRemainderDate,
          ),
        ],
        LookupPickerField(
          label: 'contracts.treasury',
          type: LookupType.treasuries,
          icon: Icons.account_balance_outlined,
          selectedId: controller.treasuryId,
          required: true,
          onSelected: (treasury) => controller.setTreasury(treasury?.id),
        ),
      ],
    );
  }
}

class _PriceField extends StatelessWidget {
  const _PriceField({required this.controller, required this.label});

  final ContractFormController controller;
  final String label;

  @override
  Widget build(BuildContext context) {
    return AppFormField(
      label: label,
      controller: controller.cashPrice,
      required: true,
      validator: ContractFormValidators.positive,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: AppInputFormatters.decimal(),
      prefixIcon: Icons.sell_outlined,
    );
  }
}

/// كل قد إيه القسط: شهري، كل شهرين، ...
class _FrequencyChips extends StatelessWidget {
  const _FrequencyChips({required this.value, required this.onChanged});

  final PaymentFrequency value;
  final ValueChanged<PaymentFrequency> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppFieldLabel(label: 'contracts.frequency'.tr(), required: true),
        SizedBox(height: 8.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            for (final frequency in PaymentFrequency.selectable)
              ChoiceChip(
                label: Text(frequency.label),
                selected: frequency == value,
                onSelected: (_) => onChanged(frequency),
                showCheckmark: false,
                selectedColor: AppColors.mainLight,
                backgroundColor: AppColors.bgSecondary,
                side: BorderSide(
                  color: frequency == value
                      ? AppColors.mainAppColor
                      : AppColors.border,
                ),
                labelStyle: AppTextTheme.caption.copyWith(
                  color: frequency == value
                      ? AppColors.mainAppColor
                      : AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.r),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _CustomAmountSwitch extends StatelessWidget {
  const _CustomAmountSwitch({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    // الـ ListTile بيرسم الـ ink على أقرب Material، والكارت اللي فوقه
    // ملوّن فكان هيغطّيه.
    return Material(
      type: MaterialType.transparency,
      child: SwitchListTile.adaptive(
      value: value,
      onChanged: onChanged,
      contentPadding: EdgeInsets.zero,
      dense: true,
      activeTrackColor: AppColors.mainAppColor,
      title: Text(
        'contracts.custom_amount_switch'.tr(),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: AppTextTheme.caption.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        'contracts.custom_amount_switch_sub'.tr(),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
      ),
      ),
    );
  }
}

/// "الباقي: X" في الكاش — بيتحصّل مرة واحدة في التاريخ اللي تحته.
class _RemainderNote extends StatelessWidget {
  const _RemainderNote({required this.amount});

  final num amount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.warningLight,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 18.sp, color: AppColors.warning),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              'contracts.remainder_note'
                  .tr(namedArgs: {'amount': AppFormat.money(amount)}),
              style: AppTextTheme.caption.copyWith(color: AppColors.warning),
            ),
          ),
        ],
      ),
    );
  }
}
