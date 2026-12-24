import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/inventory_model.dart';
import '../../../../../models/warehouse_model.dart';
import '../../../../shared/logic/warehouse_actions_bloc.dart';
import '../../../inventory/presentation/logic/inventory_bloc.dart';
import '../logic/warehouse_details_bloc.dart';
import '../widget/warehouse_details_body.dart';
import '../widget/warehouse_details_listener.dart';
import '../widget/warehouse_details_menu.dart';

/// تفاصيل مخزن: الـ Header، وإجماليات المخزن، وجرده (بحث + الكل/متاح/نفد).
///
/// [summary] من كارت الملخص بيخلي الـ Header يظهر على طول من غير طلب.
class WarehouseDetailsScreen extends StatelessWidget {
  const WarehouseDetailsScreen({
    super.key,
    required this.warehouseId,
    this.summary,
    this.warehouse,
  });

  final int warehouseId;
  final WarehouseSummary? summary;

  /// لو اتبعت `Warehouse` بس (من غير أرقام).
  final Warehouse? warehouse;

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewWarehouses) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'warehouses.details_title'),
        body: NoPermissionView(),
      );
    }

    final initial = summary?.warehouse ?? warehouse;

    return MultiBlocProvider(
      providers: [
        BlocProvider<WarehouseDetailsBloc>(
          create: (_) {
            final bloc = getIt<WarehouseDetailsBloc>(
              param1: warehouseId,
              param2: initial,
            );
            if (initial == null) bloc.add(const LoadWarehouseDetailsEvent());
            return bloc;
          },
        ),
        BlocProvider<InventoryBloc>(
          create: (_) => getIt<InventoryBloc>(
            param1: InventoryFilter(
              warehouseId: warehouseId,
              warehouseName: initial?.name,
            ),
          )..add(const LoadPageEvent()),
        ),
        BlocProvider<WarehouseActionsBloc>(
          create: (_) => getIt<WarehouseActionsBloc>(),
        ),
      ],
      child: WarehouseDetailsListener(
        child: Scaffold(
          appBar: const CustomAppBar(
            title: 'warehouses.details_title',
            actions: [WarehouseDetailsMenu()],
          ),
          body: WarehouseDetailsBody(summary: summary),
        ),
      ),
    );
  }
}
