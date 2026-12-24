import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../representatives/presentation/shared/paged_search_body.dart';
import '../../../../../models/inventory_model.dart';
import '../../../../shared/logic/stock_alerts_bloc.dart';
import '../../../../shared/logic/warehouses_bloc.dart';
import '../../../../shared/stock_alerts_action.dart';
import '../logic/inventory_bloc.dart';
import '../widget/inventory_active_filters.dart';
import '../widget/inventory_filter_action.dart';
import '../widget/inventory_list.dart';
import '../widget/inventory_totals_card.dart';

/// جرد المخزون (كل المخازن أو مخزن واحد) — `Warehouses.View`.
///
/// فوق: البحث (400ms)، والفلاتر المفعّلة، وكارت الإجماليات ثابت (بيختفي
/// والكيبورد مفتوح عشان الليستة تفضل ظاهرة على الشاشات الصغيرة).
class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key, this.warehouseId});

  /// فلتر مبدئي بمخزن (من `?warehouseId=`).
  final int? warehouseId;

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewWarehouses) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'inventory.title'),
        body: NoPermissionView(),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<InventoryBloc>(
          create: (_) => getIt<InventoryBloc>(
            param1: InventoryFilter(warehouseId: warehouseId),
          )..add(const LoadPageEvent()),
        ),
        // للفلتر — بيتحمّل أول ما الشيت تتفتح.
        BlocProvider<WarehousesBloc>(create: (_) => getIt<WarehousesBloc>()),
        BlocProvider<StockAlertsBloc>(
          create: (_) =>
              getIt<StockAlertsBloc>()..add(const LoadStockAlertsEvent()),
        ),
      ],
      child: const _InventoryView(),
    );
  }
}

class _InventoryView extends StatelessWidget {
  const _InventoryView();

  @override
  Widget build(BuildContext context) {
    final hPadding = context.contentHorizontalPadding(16.w);

    return PagedSearchListener<InventoryBloc, InventoryRow>(
      child: Scaffold(
        appBar: const CustomAppBar(
          title: 'inventory.title',
          actions: [InventoryFilterAction(), StockAlertsAction()],
        ),
        body: Column(
          children: [
            PagedSearchToolbar<InventoryBloc>(
              hintText: 'inventory.search_hint'.tr(),
            ),
            const InventoryActiveFilters(),
            if (!context.isKeyboardVisible)
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  hPadding,
                  0,
                  hPadding,
                  10.h,
                ),
                child: const InventoryTotalsCard(),
              ),
            const Expanded(child: InventoryList()),
          ],
        ),
      ),
    );
  }
}
