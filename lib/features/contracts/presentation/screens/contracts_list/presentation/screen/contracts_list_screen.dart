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
import '../../../../shared/logic/contract_lookups_bloc.dart';
import '../logic/contracts_list_bloc.dart';
import '../widget/contracts_add_fab.dart';
import '../widget/contracts_list_body.dart';
import '../widget/contracts_list_listener.dart';
import '../widget/contracts_list_toolbar.dart';

/// ليستة المبيعات — محتاجة صلاحية `Clients.View`.
class ContractsListScreen extends StatelessWidget {
  const ContractsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewContracts) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'contracts.title'),
        body: NoPermissionView(),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<ContractsListBloc>(
          create: (_) =>
              getIt<ContractsListBloc>()..add(const LoadContractsEvent()),
        ),
        // للفلترة بالمندوب — بيتحمّل لما الفلتر يتفتح بس.
        BlocProvider<ContractLookupsBloc>(
          create: (_) => getIt<ContractLookupsBloc>(),
        ),
      ],
      child: const _ContractsListView(),
    );
  }
}

class _ContractsListView extends StatefulWidget {
  const _ContractsListView();

  @override
  State<_ContractsListView> createState() => _ContractsListViewState();
}

class _ContractsListViewState extends State<_ContractsListView> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final permissions = getIt<PermissionsService>();

    return ContractsListListener(
      child: Scaffold(
        appBar: CustomAppBar(
          title: 'contracts.title',
          actions: [
            // طلبات العملاء مش بتتفلتر للمندوب على السيرفر، فبتتخفي عنه.
            if (permissions.canViewClientOrders)
              IconButton(
                tooltip: 'client_orders.title'.tr(),
                onPressed: () => context.push(AppRouter.clientOrders),
                icon: Icon(Icons.shopping_bag_outlined, size: 24.sp),
              ),
          ],
        ),
        floatingActionButton: PermissionGuard(
          allowed: permissions.canManageContracts,
          child: const ContractsAddFab(),
        ),
        body: Column(
          children: [
            ContractsListToolbar(searchController: _searchController),
            const Expanded(child: ContractsListBody()),
          ],
        ),
      ),
    );
  }
}
