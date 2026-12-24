import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/clients_list_bloc.dart';
import '../widget/clients_add_fab.dart';
import '../widget/clients_list_body.dart';
import '../widget/clients_list_listener.dart';
import '../widget/clients_list_toolbar.dart';

/// ليستة العملاء — محتاجة صلاحية `Clients.View`.
class ClientsListScreen extends StatelessWidget {
  const ClientsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewClients) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'clients.title'),
        body: NoPermissionView(),
      );
    }

    return BlocProvider<ClientsListBloc>(
      create: (_) => getIt<ClientsListBloc>()..add(const LoadClientsEvent()),
      child: const _ClientsListView(),
    );
  }
}

class _ClientsListView extends StatefulWidget {
  const _ClientsListView();

  @override
  State<_ClientsListView> createState() => _ClientsListViewState();
}

class _ClientsListViewState extends State<_ClientsListView> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final permissions = getIt<PermissionsService>();

    return ClientsListListener(
      child: Scaffold(
        appBar: CustomAppBar(
          title: 'clients.title',
          actions: [
            // القائمة السوداء مش بتتفلتر للمندوب على السيرفر، فبتتخفي عنه.
            if (permissions.canViewBlacklist)
              IconButton(
                tooltip: 'clients.blacklist_title'.tr(),
                onPressed: () => context.push(AppRouter.clientsBlacklist),
                icon: Icon(Icons.gpp_maybe_outlined, size: 24.sp),
              ),
          ],
        ),
        floatingActionButton: PermissionGuard(
          allowed: permissions.canManageClients,
          child: const ClientsAddFab(),
        ),
        body: Column(
          children: [
            ClientsListToolbar(searchController: _searchController),
            const Expanded(child: ClientsListBody()),
          ],
        ),
      ),
    );
  }
}
