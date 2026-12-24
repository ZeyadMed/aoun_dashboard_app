import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../shared/direct/direct_fields.dart';
import '../../../../shared/fields_row.dart';
import 'direct_contract_controller.dart';

/// الكاش: المدفوع (`downPayment`)، الباقي، وتاريخ تحصيل الباقي لو فيه باقي.
class DirectCashFields extends StatelessWidget {
  const DirectCashFields({super.key, required this.controller});

  final DirectContractController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final remaining = c.cashRemaining;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14.h,
      children: [
        FieldsRow(
          children: [
            DirectTextField(
              label: 'direct_contract.field.paid'.tr(),
              controller: c.downPayment,
              hint: '0.00',
              ltr: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: AppInputFormatters.decimal(),
              errorText: c.isCashOverpaid
                  ? 'direct_contract.msg.cash_overpaid'.tr()
                  : c.visibleError(DirectField.downPayment),
              onChanged: (_) => c.touch(DirectField.downPayment),
            ),
            DirectReadOnlyField(
              label: 'direct_contract.field.remaining'.tr(),
              value: AppFormat.number(remaining),
              ltr: true,
            ),
          ],
        ),
        if (remaining > 0)
          DirectDateField(
            label: 'direct_contract.field.remainder_date'.tr(),
            value: c.firstInstallmentDate,
            formatted: AppFormat.date(c.firstInstallmentDate),
            onChanged: c.setFirstInstallmentDate,
          ),
      ],
    );
  }
}
