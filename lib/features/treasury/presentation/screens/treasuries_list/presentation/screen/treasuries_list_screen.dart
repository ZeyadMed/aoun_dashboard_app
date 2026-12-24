import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../shared/logic/treasuries_bloc.dart';
import '../widget/treasuries_add_fab.dart';
import '../widget/treasuries_list_body.dart';
import '../widget/treasuries_list_listener.dart';
import '../widget/treasuries_transfer_action.dart';

/// ليستة الخزن (`GET treasuries`) — محتاجة `Treasury.View`.
///
/// فوقها إجمالي الأرصدة، و"خزنة جديدة" و"تحويل" لـ `Treasury.FullAccess` بس.
/// الليستة بتتحدّث لوحدها بعد أي عملية في الموديول.
class TreasuriesListScreen extends StatelessWidget {
  const TreasuriesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewTreasury) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'treasuries.title'),
        body: NoPermissionView(),
      );
    }

    return BlocProvider<TreasuriesBloc>(
      create: (_) => getIt<TreasuriesBloc>()..add(const LoadTreasuriesEvent()),
      child: const _TreasuriesListView(),
    );
  }
}

class _TreasuriesListView extends StatelessWidget {
  const _TreasuriesListView();

  @override
  Widget build(BuildContext context) {
    final canManage = getIt<PermissionsService>().canManageTreasury;

    return TreasuriesListListener(
      child: Scaffold(
        appBar: CustomAppBar(
          title: 'treasuries.title',
          actions: [if (canManage) const TreasuriesTransferAction()],
        ),
        floatingActionButton: canManage ? const TreasuriesAddFab() : null,
        body: TreasuriesListBody(bottomPadding: canManage ? 96 : 24),
      ),
    );
  }
}
