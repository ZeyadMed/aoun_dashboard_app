import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../shared/direct/direct_fields.dart';
import '../../../../shared/direct/direct_select.dart';
import 'direct_cash_fields.dart';
import 'direct_contract_controller.dart';
import 'direct_deferred_fields.dart';
import 'direct_lookup_options.dart';

/// الخطوة 3: السعر والخزينة، وبعدها حقول الكاش أو الآجل، والملاحظات.
class DirectPaymentStep extends StatelessWidget {
  const DirectPaymentStep({super.key, required this.controller});

  final DirectContractController controller;

  @override
  Widget build(BuildContext context) {
    final lookups = context.directLookups;
    final c = controller;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14.h,
      children: [
        DirectTextField(
          label: DirectField.cashPrice.label,
          required: true,
          controller: c.cashPrice,
          hint: '0.00',
          ltr: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: AppInputFormatters.decimal(),
          errorText: c.visibleError(DirectField.cashPrice),
          onChanged: (_) => c.touch(DirectField.cashPrice),
        ),
        DirectSelectField(
          label:
              (c.isCash
                      ? 'direct_contract.treasury_cash'
                      : 'direct_contract.treasury_down')
                  .tr(),
          required: true,
          options: DirectLookupOptions.treasuries(lookups),
          selectedId: c.treasuryId,
          placeholder: 'direct_contract.choose_treasury'.tr(),
          searchHint: 'direct_contract.search_treasury'.tr(),
          errorText: c.visibleError(DirectField.treasuryId),
          onSelected: c.setTreasury,
        ),
        if (c.isCash)
          DirectCashFields(controller: c)
        else
          DirectDeferredFields(controller: c),
        DirectTextField(
          label: 'direct_contract.field.notes'.tr(),
          note: 'direct_contract.optional'.tr(),
          controller: c.notes,
          maxLines: 3,
        ),
      ],
    );
  }
}
