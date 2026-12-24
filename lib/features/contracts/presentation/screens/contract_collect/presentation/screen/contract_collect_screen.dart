import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/lookup_models.dart';
import '../../../../shared/logic/contract_lookups_bloc.dart';
import '../../../contract_details/presentation/logic/contract_details_bloc.dart';
import '../logic/contract_collect_bloc.dart';
import '../widget/contract_collect_body.dart';
import '../widget/contract_collect_listener.dart';

/// تحصيل دفعة على العقد، أو تعديل دفعة لو [voucherId] موجود.
///
/// الدفعة بتتسجّل على العقد كله والسيرفر بيوزّعها على الأقساط بالترتيب،
/// والشاشة بتعرض معاينة لايف للتوزيع ده. محتاجة `Clients.FullAccess`.
///
/// [amount] بييجي متعبّي من "القسط القادم" في تفاصيل العقد.
class ContractCollectScreen extends StatelessWidget {
  const ContractCollectScreen({
    super.key,
    required this.contractId,
    this.amount,
    this.voucherId,
  });

  final int contractId;
  final num? amount;

  /// `payments[].id` — موجود في التعديل بس.
  final int? voucherId;

  bool get _isEdit => voucherId != null;

  String get _title =>
      _isEdit ? 'installments.edit_title_plain' : 'installments.collect_title';

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canManageContracts) {
      return Scaffold(
        appBar: CustomAppBar(title: _title),
        body: const NoPermissionView(),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<ContractDetailsBloc>(
          create: (_) => getIt<ContractDetailsBloc>()
            ..add(LoadContractDetailsEvent(contractId)),
        ),
        BlocProvider<ContractLookupsBloc>(
          create: (_) => getIt<ContractLookupsBloc>()
            ..add(const LoadContractLookupsEvent({LookupType.treasuries})),
        ),
        BlocProvider<ContractCollectBloc>(
          create: (_) => getIt<ContractCollectBloc>(),
        ),
      ],
      child: ContractCollectListener(
        child: Scaffold(
          appBar: CustomAppBar(title: _title),
          body: ContractCollectBody(
            contractId: contractId,
            initialAmount: amount,
            voucherId: voucherId,
          ),
        ),
      ),
    );
  }
}
