import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/contract_client_ref.dart';
import '../../../../../models/contract_details_model.dart';
import '../../../../shared/logic/contract_lookups_bloc.dart';
import '../logic/contract_form_bloc.dart';
import '../widget/contract_form_loader.dart';
import '../widget/contract_form_view.dart';
import '../widget/contract_not_editable_view.dart';

/// فورم العقد: إنشاء ([contractId] = `null`) أو تعديل، عادي (من المخزن)
/// أو مباشر.
///
/// محتاج صلاحية `Clients.FullAccess`. في التعديل، نوع العقد بيتحدد من
/// العقد نفسه مش من [isDirect]، لأن تعديل عقد مخزن على endpoint المباشر
/// بيرجع 400.
class ContractFormScreen extends StatelessWidget {
  const ContractFormScreen({
    super.key,
    this.contractId,
    this.isDirect = false,
    this.initial,
    this.client,
  });

  final int? contractId;
  final bool isDirect;

  /// العقد من شاشة التفاصيل. لو `null` في التعديل، [ContractFormLoader]
  /// بيجيبه الأول.
  final ContractDetails? initial;

  /// العميل المحدد مسبقاً (من شاشة العميل).
  final ContractClientRef? client;

  bool get _isEdit => contractId != null;

  @override
  Widget build(BuildContext context) {
    final title = _isEdit
        ? 'contracts.edit_title'
        : (isDirect ? 'contracts.new_direct_title' : 'contracts.new_title');

    if (!getIt<PermissionsService>().canManageContracts) {
      return Scaffold(
        appBar: CustomAppBar(title: title),
        body: const NoPermissionView(),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<ContractFormBloc>(create: (_) => getIt<ContractFormBloc>()),
        BlocProvider<ContractLookupsBloc>(
          create: (_) => getIt<ContractLookupsBloc>(),
        ),
      ],
      child: Scaffold(
        appBar: CustomAppBar(title: title),
        body: _isEdit && initial == null
            ? ContractFormLoader(contractId: contractId!, builder: _form)
            : _form(initial),
      ),
    );
  }

  Widget _form(ContractDetails? details) {
    if (details != null && !details.isEditable) {
      return ContractNotEditableView(details: details);
    }

    return ContractFormView(
      isDirect: details?.contract.isDirectContract ?? isDirect,
      initial: details,
      client: details == null ? client : null,
    );
  }
}
