import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../shared/picker_fields.dart';
import 'contract_client_field.dart';
import 'contract_form_controller.dart';

/// الخطوة 1: العميل، ونوع الدفع (آجل | كاش)، وتاريخ البيع.
class ContractClientStep extends StatelessWidget {
  const ContractClientStep({super.key, required this.controller});

  final ContractFormController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14.h,
      children: [
        AppFormSection(
          title: 'contracts.section_client'.tr(),
          icon: Icons.person_outline,
          children: [
            ContractClientField(
              value: controller.client,
              onChanged: controller.setClient,
            ),
          ],
        ),
        AppFormSection(
          title: 'contracts.section_sale'.tr(),
          icon: Icons.receipt_long_outlined,
          children: [
            _PaymentTypeSelector(
              value: controller.paymentType,
              onChanged: controller.setPaymentType,
            ),
            DatePickerField(
              label: 'contracts.sale_date',
              value: controller.saleDate,
              required: true,
              onChanged: controller.setSaleDate,
            ),
          ],
        ),
      ],
    );
  }
}

class _PaymentTypeSelector extends StatelessWidget {
  const _PaymentTypeSelector({required this.value, required this.onChanged});

  final PaymentType value;
  final ValueChanged<PaymentType> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppFieldLabel(label: 'contracts.payment_type'.tr(), required: true),
        SizedBox(height: 8.h),
        SegmentedButton<PaymentType>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: PaymentType.deferred,
              icon: Icon(Icons.calendar_month_outlined, size: 18.sp),
              label: Text(PaymentType.deferred.label, maxLines: 1),
            ),
            ButtonSegment(
              value: PaymentType.cash,
              icon: Icon(Icons.payments_outlined, size: 18.sp),
              label: Text(PaymentType.cash.label, maxLines: 1),
            ),
          ],
          selected: {value},
          onSelectionChanged: (selection) => onChanged(selection.first),
          style: SegmentedButton.styleFrom(
            selectedBackgroundColor: AppColors.mainLight,
            selectedForegroundColor: AppColors.mainAppColor,
            foregroundColor: AppColors.textSecondary,
            side: const BorderSide(color: AppColors.border),
            textStyle: AppTextTheme.body2.copyWith(fontWeight: FontWeight.w600),
            minimumSize: Size(0, 44.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          (value.isCash
                  ? 'contracts.payment_type_cash_hint'
                  : 'contracts.payment_type_deferred_hint')
              .tr(),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
        ),
      ],
    );
  }
}
