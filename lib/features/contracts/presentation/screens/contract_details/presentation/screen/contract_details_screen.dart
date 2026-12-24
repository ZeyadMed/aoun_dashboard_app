import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/contract_actions_bloc.dart';
import '../logic/contract_details_bloc.dart';
import '../widget/contract_details_body.dart';
import '../widget/contract_details_listener.dart';

/// تفاصيل العقد: الملخص، القسط القادم، والأقساط والدفعات والأصناف.
///
/// محتاجة `Clients.View`. التعديل والإلغاء والحذف محتاجين `FullAccess`.
class ContractDetailsScreen extends StatelessWidget {
  const ContractDetailsScreen({super.key, required this.contractId});

  final int contractId;

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewContracts) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'contracts.details_title'),
        body: NoPermissionView(),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<ContractDetailsBloc>(
          create: (_) => getIt<ContractDetailsBloc>()
            ..add(LoadContractDetailsEvent(contractId)),
        ),
        BlocProvider<ContractActionsBloc>(
          create: (_) => getIt<ContractActionsBloc>(),
        ),
      ],
      child: _ContractDetailsView(contractId: contractId),
    );
  }
}

class _ContractDetailsView extends StatefulWidget {
  const _ContractDetailsView({required this.contractId});

  final int contractId;

  @override
  State<_ContractDetailsView> createState() => _ContractDetailsViewState();
}

class _ContractDetailsViewState extends State<_ContractDetailsView> {
  int _tab = ContractDetailsTabs.installments;

  @override
  Widget build(BuildContext context) {
    return ContractDetailsListener(
      child: DefaultTabController(
        length: ContractDetailsTabs.count,
        child: Scaffold(
          body: ContractDetailsBody(
            contractId: widget.contractId,
            tab: _tab,
            onTabChanged: (index) => setState(() => _tab = index),
          ),
        ),
      ),
    );
  }
}
