import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../contracts/models/lookup_models.dart';
import '../../../contracts/presentation/shared/logic/contract_lookups_bloc.dart';
import '../../../contracts/presentation/shared/lookup_picker_sheet.dart';
import '../../../contracts/presentation/shared/picker_fields.dart';
import '../../models/sub_account_model.dart';

/// "تابع لـ": الإدارة (أول اختيار) أو مندوب — للأدمن بس.
///
/// [selectedId] = `0` للإدارة. محتاج [ContractLookupsBloc] فوقه (المناديب).
class SubAccountOwnerField extends StatelessWidget {
  const SubAccountOwnerField({
    super.key,
    required this.selectedId,
    required this.onChanged,
    this.fallbackName,
  });

  final int selectedId;
  final ValueChanged<int> onChanged;

  /// اسم المندوب لو القايمة لسه متحمّلتش (التعديل).
  final String? fallbackName;

  bool get _isManagement => selectedId == SubAccountsFilter.managementId;

  @override
  Widget build(BuildContext context) {
    final name = context.select<ContractLookupsBloc, String?>(
      (bloc) => bloc.state.data?.nameOf(LookupType.representatives, selectedId),
    );
    final management = 'sub_accounts.management'.tr();

    return PickerFieldBox(
      label: 'sub_accounts.owner'.tr(),
      value: _isManagement
          ? management
          : (name ?? fallbackName ?? '#$selectedId'),
      hint: 'contracts.choose'.tr(),
      icon: _isManagement ? Icons.apartment_outlined : Icons.badge_outlined,
      required: true,
      onTap: () async {
        final picked = await LookupPickerSheet.show(
          context,
          title: 'sub_accounts.owner'.tr(),
          type: LookupType.representatives,
          selectedId: _isManagement ? null : selectedId,
          allowNone: true,
          noneLabel: management,
        );
        if (picked == null) return;
        onChanged(picked.value?.id ?? SubAccountsFilter.managementId);
      },
    );
  }
}
