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
import '../../../../shared/logic/stock_alerts_bloc.dart';
import '../../../../shared/stock_alerts_action.dart';
import '../logic/warehouses_summary_bloc.dart';
import '../widget/warehouses_add_fab.dart';
import '../widget/warehouses_body.dart';
import '../widget/warehouses_listener.dart';

/// ملخص المخازن — محتاج `Warehouses.View` (كل الأدوار). المندوب بيشوف
/// المخازن اللي فيها حركة من عقوده أو فواتيره بس.
class WarehousesScreen extends StatelessWidget {
  const WarehousesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewWarehouses) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'warehouses.title'),
        body: NoPermissionView(),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<WarehousesSummaryBloc>(
          create: (_) =>
              getIt<WarehousesSummaryBloc>()
                ..add(const LoadWarehousesSummaryEvent()),
        ),
        BlocProvider<StockAlertsBloc>(
          create: (_) =>
              getIt<StockAlertsBloc>()..add(const LoadStockAlertsEvent()),
        ),
      ],
      child: WarehousesListener(
        child: Scaffold(
          appBar: CustomAppBar(
            title: 'warehouses.title',
            actions: [
              IconButton(
                tooltip: 'inventory.title'.tr(),
                onPressed: () => context.push(AppRouter.inventory),
                icon: Icon(Icons.fact_check_outlined, size: 24.sp),
              ),
              const StockAlertsAction(),
            ],
          ),
          floatingActionButton: const WarehousesAddFab(),
          body: const WarehousesBody(),
        ),
      ),
    );
  }
}
