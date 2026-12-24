import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/client_actions_bloc.dart';
import '../logic/client_collect_bloc.dart';
import '../logic/client_contracts_bloc.dart';
import '../logic/client_details_bloc.dart';
import '../logic/client_statement_bloc.dart';
import '../widget/client_details_body.dart';
import '../widget/client_details_listener.dart';
import '../widget/new_contract_fab.dart';

/// تفاصيل العميل: بيانات، إحصائيات، وعقود.
class ClientDetailsScreen extends StatelessWidget {
  const ClientDetailsScreen({super.key, required this.clientId});

  final int clientId;

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewClients) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'clients.details_title'),
        body: NoPermissionView(),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<ClientDetailsBloc>(
          create: (_) =>
              getIt<ClientDetailsBloc>()..add(LoadClientDetailsEvent(clientId)),
        ),
        BlocProvider<ClientContractsBloc>(
          create: (_) => getIt<ClientContractsBloc>()
            ..add(LoadClientContractsEvent(clientId)),
        ),
        BlocProvider<ClientStatementBloc>(
          create: (_) => getIt<ClientStatementBloc>()
            ..add(LoadClientStatementEvent(clientId)),
        ),
        BlocProvider<ClientActionsBloc>(
          create: (_) => getIt<ClientActionsBloc>(),
        ),
        BlocProvider<ClientCollectBloc>(
          create: (_) => getIt<ClientCollectBloc>(),
        ),
      ],
      child: _ClientDetailsView(clientId: clientId),
    );
  }
}

class _ClientDetailsView extends StatefulWidget {
  const _ClientDetailsView({required this.clientId});

  final int clientId;

  @override
  State<_ClientDetailsView> createState() => _ClientDetailsViewState();
}

class _ClientDetailsViewState extends State<_ClientDetailsView> {
  int _tab = ClientDetailsTabs.info;

  @override
  Widget build(BuildContext context) {
    return ClientDetailsListener(
      clientId: widget.clientId,
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          floatingActionButton: PermissionGuard(
            allowed: getIt<PermissionsService>().canManageContracts,
            child: NewContractFab(clientId: widget.clientId),
          ),
          body: ClientDetailsBody(
            clientId: widget.clientId,
            tab: _tab,
            onTabChanged: (index) => setState(() => _tab = index),
          ),
        ),
      ),
    );
  }
}
