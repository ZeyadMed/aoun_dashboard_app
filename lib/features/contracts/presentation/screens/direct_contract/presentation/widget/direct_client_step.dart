import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../shared/direct/direct_fields.dart';
import '../../../../shared/direct/direct_select.dart';
import 'direct_contract_controller.dart';
import 'direct_contract_type_selector.dart';
import 'direct_lookup_options.dart';

/// الخطوة 1: نوع العقد، العميل، تاريخ البيع، المندوب، ونسبته.
class DirectClientStep extends StatelessWidget {
  const DirectClientStep({super.key, required this.controller});

  final DirectContractController controller;

  @override
  Widget build(BuildContext context) {
    final lookups = context.directLookups;
    final c = controller;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14.h,
      children: [
        DirectFieldShell(
          label: DirectField.paymentType.label,
          required: true,
          helperText: c.isCash ? 'direct_contract.cash_hint'.tr() : null,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: DirectContractTypeSelector(
              value: c.paymentType,
              locked: c.isEdit,
              onChanged: c.setPaymentType,
            ),
          ),
        ),
        DirectSelectField(
          label: DirectField.clientId.label,
          required: true,
          options: DirectLookupOptions.clients(lookups),
          selectedId: c.clientId,
          fallbackName: c.clientFallbackName,
          placeholder: 'direct_contract.choose_client'.tr(),
          searchHint: 'direct_contract.search_client'.tr(),
          errorText: c.visibleError(DirectField.clientId),
          onSelected: c.setClient,
        ),
        DirectDateField(
          label: DirectField.dateOfSale.label,
          required: true,
          value: c.dateOfSale,
          formatted: AppFormat.date(c.dateOfSale),
          onChanged: c.setDateOfSale,
        ),
        DirectSelectField(
          label: 'direct_contract.field.representative'.tr(),
          note: 'direct_contract.optional'.tr(),
          options: DirectLookupOptions.items(lookups.representatives),
          selectedId: c.representativeId,
          fallbackName: c.representativeFallbackName,
          placeholder: 'direct_contract.management'.tr(),
          noneLabel: 'direct_contract.management'.tr(),
          searchHint: 'direct_contract.search_representative'.tr(),
          onSelected: c.setRepresentative,
        ),
        if (c.showCommission)
          DirectTextField(
            label: DirectField.representativeCommissionPercent.label,
            note: 'direct_contract.commission_note'.tr(),
            controller: c.commission,
            suffixText: '%',
            ltr: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: AppInputFormatters.decimal(),
            errorText: c.visibleError(
              DirectField.representativeCommissionPercent,
            ),
            onChanged: (_) =>
                c.touch(DirectField.representativeCommissionPercent),
          ),
      ],
    );
  }
}
