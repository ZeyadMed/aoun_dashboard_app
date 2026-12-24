import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../clients/models/client_change.dart';
import '../../../../../../clients/models/client_details_model.dart';
import '../../../../../models/contract_client_ref.dart';
import '../../../../shared/picker_fields.dart';
import 'client_picker_sheet.dart';

/// عميل العقد: اختيار من الليستة، أو "+ عميل جديد" وبعد الحفظ بيتحدد
/// لوحده.
class ContractClientField extends StatelessWidget {
  const ContractClientField({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final ContractClientRef? value;
  final ValueChanged<ContractClientRef> onChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await ClientPickerSheet.show(context, selectedId: value?.id);
    if (picked != null) onChanged(picked);
  }

  /// فورم العميل بيرجع من غير نتيجة، فبنسمع لـ [ClientCreated] وهو
  /// مفتوح.
  Future<void> _create(BuildContext context) async {
    ClientDetails? created;
    final subscription = getIt<ClientsChangeNotifier>().changes.listen((change) {
      if (change is ClientCreated) created = change.client;
    });

    await context.push(AppRouter.clientCreate);
    await subscription.cancel();

    final client = created;
    if (client != null) {
      onChanged(
        ContractClientRef(
          id: client.id,
          name: client.fullName,
          phone: client.phoneNumber,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final client = value;
    final name = client == null
        ? null
        : (client.name.isEmpty
            ? 'contracts.client_no'.tr(namedArgs: {'id': '${client.id}'})
            : client.name);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FormField<int>(
          key: ValueKey('client-${client?.id}'),
          initialValue: client?.id,
          validator: (id) =>
              id == null ? 'contracts.validation.client_required'.tr() : null,
          builder: (field) => PickerFieldBox(
            label: 'contracts.client'.tr(),
            value: name,
            hint: 'contracts.choose_client'.tr(),
            icon: Icons.person_search_outlined,
            required: true,
            errorText: field.errorText,
            helperText: client?.phone,
            onTap: () => _pick(context),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton.icon(
            onPressed: () => _create(context),
            icon: Icon(Icons.person_add_alt_1_outlined, size: 18.sp),
            label: Text(
              'contracts.new_client'.tr(),
              style: AppTextTheme.caption.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.mainAppColor,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
