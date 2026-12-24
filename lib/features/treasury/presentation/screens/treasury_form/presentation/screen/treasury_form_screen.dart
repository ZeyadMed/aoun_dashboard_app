import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../contracts/models/lookup_models.dart';
import '../../../../../../contracts/presentation/shared/logic/contract_lookups_bloc.dart';
import '../../../../../models/treasury_model.dart';
import '../../../../shared/logic/treasury_actions_bloc.dart';
import '../widget/treasury_form_loader.dart';
import '../widget/treasury_form_read_only.dart';
import '../widget/treasury_form_view.dart';

/// فورم إضافة خزنة ([treasuryId] = `null`) أو تعديلها. محتاج
/// `Treasury.FullAccess`.
class TreasuryFormScreen extends StatelessWidget {
  const TreasuryFormScreen({super.key, this.treasuryId, this.initial});

  final int? treasuryId;

  /// الخزنة الحالية (من التفاصيل). لو `null` في التعديل، [TreasuryFormLoader]
  /// بيجيبها الأول.
  final Treasury? initial;

  @override
  Widget build(BuildContext context) {
    final isEdit = treasuryId != null;
    final title = isEdit ? 'treasuries.edit_title' : 'treasuries.add_title';

    if (!getIt<PermissionsService>().canManageTreasury) {
      return Scaffold(
        appBar: CustomAppBar(title: title),
        body: const NoPermissionView(),
      );
    }

    Widget form(Treasury? t) {
      if (t != null && t.type.isProfits) {
        return TreasuryFormReadOnly(treasury: t);
      }
      return MultiBlocProvider(
        providers: [
          BlocProvider<TreasuryActionsBloc>(
            create: (_) => getIt<TreasuryActionsBloc>(),
          ),
          BlocProvider<ContractLookupsBloc>(
            create: (_) => getIt<ContractLookupsBloc>()
              ..add(
                const LoadContractLookupsEvent({LookupType.representatives}),
              ),
          ),
        ],
        child: TreasuryFormView(treasuryId: treasuryId, initial: t),
      );
    }

    return Scaffold(
      appBar: CustomAppBar(title: title),
      body: isEdit && initial == null
          ? TreasuryFormLoader(treasuryId: treasuryId!, builder: form)
          : form(initial),
    );
  }
}
