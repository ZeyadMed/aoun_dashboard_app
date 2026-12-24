import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../shared/direct/direct_boxes.dart';
import '../../../../shared/direct/direct_fields.dart';
import '../../../../shared/fields_row.dart';
import 'direct_contract_controller.dart';

/// الآجل: المقدم، الربح، عدد الأقساط، القسط، طريقة التقسيط، أول قسط،
/// والأقساط المخصصة.
class DirectDeferredFields extends StatelessWidget {
  const DirectDeferredFields({super.key, required this.controller});

  final DirectContractController controller;

  static const _decimal = TextInputType.numberWithOptions(decimal: true);

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final custom = c.isCustomInstallmentAmount;
    final last = c.lastInstallment;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14.h,
      children: [
        FieldsRow(
          children: [
            DirectTextField(
              label: DirectField.downPayment.label,
              controller: c.downPayment,
              hint: '0.00',
              ltr: true,
              keyboardType: _decimal,
              inputFormatters: AppInputFormatters.decimal(),
              errorText: c.visibleError(DirectField.downPayment),
              onChanged: (_) => c.touch(DirectField.downPayment),
            ),
            DirectTextField(
              label: DirectField.profitRate.label,
              required: true,
              controller: c.profitRate,
              suffixText: '%',
              ltr: true,
              keyboardType: _decimal,
              inputFormatters: AppInputFormatters.decimal(),
              errorText: c.visibleError(DirectField.profitRate),
              onChanged: (_) => c.touch(DirectField.profitRate),
            ),
          ],
        ),
        FieldsRow(
          children: [
            DirectTextField(
              label: DirectField.installmentsCount.label,
              required: true,
              controller: c.installmentsCount,
              ltr: true,
              keyboardType: TextInputType.number,
              inputFormatters: AppInputFormatters.integer(maxLength: 3),
              errorText: c.visibleError(DirectField.installmentsCount),
              onChanged: (_) => c.touch(DirectField.installmentsCount),
            ),
            _InstallmentAmount(controller: c),
          ],
        ),
        FieldsRow(
          children: [
            _FrequencyField(controller: c),
            DirectDateField(
              label: DirectField.firstInstallmentDate.label,
              required: true,
              value: c.firstInstallmentDate,
              formatted: AppFormat.date(c.firstInstallmentDate),
              onChanged: c.setFirstInstallmentDate,
            ),
          ],
        ),
        _CustomSwitch(controller: c),
        if (custom && last != null)
          DirectSummaryBox(
            children: [
              DirectSummaryRow(
                label: 'direct_contract.last_installment'.tr(),
                value: AppFormat.money(last),
                bold: true,
                color: last < 0 ? AppColors.error : null,
              ),
              if (last < 0)
                Text(
                  'direct_contract.msg.negative_last'.tr(),
                  style: AppTextTheme.caption.copyWith(
                    fontSize: 11.sp,
                    color: AppColors.error,
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

class _InstallmentAmount extends StatelessWidget {
  const _InstallmentAmount({required this.controller});

  final DirectContractController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final badge = DirectBadge(
      label:
          (c.isCustomInstallmentAmount
                  ? 'direct_contract.badge_custom'
                  : 'direct_contract.badge_auto')
              .tr(),
    );
    final label = 'direct_contract.field.installment_amount'.tr();

    if (c.isCustomInstallmentAmount) {
      return DirectTextField(
        label: label,
        trailing: badge,
        controller: c.customInstallment,
        ltr: true,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: AppInputFormatters.decimal(),
      );
    }

    return DirectReadOnlyField(
      label: label,
      trailing: badge,
      value: AppFormat.number(c.installmentAmount),
      ltr: true,
    );
  }
}

class _FrequencyField extends StatelessWidget {
  const _FrequencyField({required this.controller});

  final DirectContractController controller;

  @override
  Widget build(BuildContext context) {
    return DirectFieldShell(
      label: DirectField.paymentFrequency.label,
      required: true,
      child: DropdownButtonFormField<PaymentFrequency>(
        initialValue: controller.paymentFrequency,
        isExpanded: true,
        isDense: true,
        icon: Icon(
          Icons.keyboard_arrow_down_rounded,
          size: 18.sp,
          color: AppColors.textHint,
        ),
        borderRadius: BorderRadius.circular(8.r),
        dropdownColor: AppColors.bgSecondary,
        style: AppTextTheme.caption.copyWith(
          fontSize: 13.sp,
          color: AppColors.textPrimary,
        ),
        decoration: directInputDecoration(),
        items: [
          for (final frequency in DirectContractController.frequencies)
            DropdownMenuItem(
              value: frequency,
              child: Text(
                frequency.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        onChanged: (value) {
          if (value != null) controller.setFrequency(value);
        },
      ),
    );
  }
}

class _CustomSwitch extends StatelessWidget {
  const _CustomSwitch({required this.controller});

  final DirectContractController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.bgTertiary,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'direct_contract.custom_switch'.tr(),
                  style: AppTextTheme.caption.copyWith(
                    fontSize: 13.sp,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Switch.adaptive(
                value: controller.isCustomInstallmentAmount,
                onChanged: controller.setCustomInstallment,
                activeTrackColor: AppColors.mainAppColor,
              ),
            ],
          ),
          Text(
            'direct_contract.custom_switch_hint'.tr(),
            style: AppTextTheme.caption.copyWith(
              fontSize: 11.sp,
              color: AppColors.textHint,
            ),
          ),
        ],
      ),
    );
  }
}
