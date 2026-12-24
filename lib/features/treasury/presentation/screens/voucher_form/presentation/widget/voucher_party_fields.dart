import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../contracts/presentation/shared/picker_fields.dart';
import '../../../../shared/treasury_widgets.dart';
import '../../../../shared/vouchers/voucher_party_search_sheet.dart';
import 'voucher_classification_field.dart';
import 'voucher_form_controller.dart';

/// نوع الطرف (Chips)، وبعد اختيار نوع ليه بحث: الطرف المختار (BottomSheet
/// بحث). العميل/المورد: تنبيه إن ده مش تحصيل قسط ولا دفعة مورد. المساهم:
/// تصنيف رأس المال.
class VoucherPartyFields extends StatelessWidget {
  const VoucherPartyFields({super.key, required this.controller});

  final VoucherFormController controller;

  Future<void> _search(BuildContext context) async {
    final picked = await VoucherPartySearchSheet.show(
      context,
      type: controller.partyType,
      selectedId: controller.partyId,
    );
    if (picked != null) controller.setParty(picked);
  }

  Future<void> _choose(BuildContext context, TreasuryPartyType type) async {
    if (type == controller.partyType) return;
    controller.setPartyType(type);
    if (type.isSearchable) await _search(context);
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final types = c.partyTypes(getIt<PermissionsService>());
    final warning = switch (c.partyType) {
      TreasuryPartyType.customer => 'vouchers.customer_warning',
      TreasuryPartyType.supplier => 'vouchers.supplier_warning',
      _ => null,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12.h,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6.h,
          children: [
            AppFieldLabel(label: 'vouchers.party_type'.tr()),
            Wrap(
              spacing: 8.w,
              runSpacing: 6.h,
              children: [
                for (final type in types)
                  ChoiceChip(
                    label: Text(type.label, style: AppTextTheme.caption),
                    selected: type == c.partyType,
                    onSelected: (_) => _choose(context, type),
                  ),
              ],
            ),
          ],
        ),
        if (c.partyType.isSearchable)
          FormField<int>(
            key: ValueKey('party-${c.partyType}-${c.partyId}'),
            initialValue: c.partyId,
            validator: (id) => c.partyRequired && id == null
                ? 'vouchers.party_required'.tr()
                : null,
            builder: (field) => PickerFieldBox(
              label: c.partyType.label,
              value: c.partyId == null
                  ? null
                  : (c.partyName?.isNotEmpty ?? false)
                  ? c.partyName
                  : '#${c.partyId}',
              hint: 'vouchers.choose_party_hint'.tr(),
              icon: Icons.person_search_outlined,
              required: c.partyRequired,
              errorText: field.errorText,
              onTap: () => _search(context),
              onClear: () => c.setParty(null),
            ),
          ),
        if (warning != null) TreasuryBanner(message: warning.tr()),
        if (c.partyType == TreasuryPartyType.shareholder)
          VoucherClassificationField(controller: c),
      ],
    );
  }
}
