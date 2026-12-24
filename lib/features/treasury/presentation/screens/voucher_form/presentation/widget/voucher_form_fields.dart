import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../contracts/presentation/shared/picker_fields.dart';
import '../../../../shared/treasury_picker_field.dart';
import '../../../../shared/treasury_widgets.dart';
import '../../../../shared/vouchers/voucher_labels.dart';
import 'voucher_amount_field.dart';
import 'voucher_form_controller.dart';
import 'voucher_party_fields.dart';
import 'voucher_type_selector.dart';

/// أقسام الفورم: النوع، المبلغ والخزنة، الطرف (الجديد واليدوي بس)،
/// والتاريخ والملاحظات.
class VoucherFormFields extends StatelessWidget {
  const VoucherFormFields({super.key, required this.controller});

  final VoucherFormController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final c = controller;
        final voucher = c.voucher;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16.h,
          children: [
            if (voucher == null)
              VoucherTypeSelector(controller: c)
            else ...[
              Row(
                children: [
                  VoucherTypeChip(type: voucher.type, label: voucher.typeAr),
                  const Spacer(),
                  VoucherNumberCopy(
                    full: voucher.voucherNumber,
                    short: voucher.shortNumber,
                  ),
                ],
              ),
              if (!voucher.isManual)
                TreasuryBanner.info(
                  message: 'vouchers.edit_origin_banner'.tr(
                    namedArgs: {'type': voucher.referenceLabel},
                  ),
                ),
            ],
            AppFormSection(
              title: 'vouchers.section_amount'.tr(),
              icon: Icons.payments_outlined,
              children: [
                VoucherAmountField(controller: c),
                TreasuryPickerField(
                  selectedId: c.treasuryId,
                  onChanged: (id) => c.treasuryId = id,
                  outgoing: c.outgoing,
                  refund: c.refund,
                ),
              ],
            ),
            if (c.canEditParty)
              AppFormSection(
                title: 'vouchers.section_party'.tr(),
                icon: Icons.person_outline,
                children: [VoucherPartyFields(controller: c)],
              ),
            AppFormSection(
              title: 'vouchers.section_details'.tr(),
              icon: Icons.event_note_outlined,
              children: [
                DatePickerField(
                  label: 'treasury_common.date',
                  value: c.date,
                  required: true,
                  onChanged: (date) => c.date = date,
                ),
                AppFormField(
                  label: 'treasury_common.notes',
                  controller: c.notes,
                  maxLines: 3,
                  prefixIcon: Icons.notes_outlined,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
