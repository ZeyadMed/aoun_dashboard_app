import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../shared/logic/stock_alerts_bloc.dart';
import '../widget/stock_alerts_body.dart';
import '../widget/stock_alerts_listener.dart';

/// تنبيهات المخزون — `Warehouses.View`. محسوبة على إجمالي الكمية في كل
/// المخازن، للمنتجات النشطة بس.
class StockAlertsScreen extends StatelessWidget {
  const StockAlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewWarehouses) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'stock_alerts.title'),
        body: NoPermissionView(),
      );
    }

    return BlocProvider<StockAlertsBloc>(
      create: (_) =>
          getIt<StockAlertsBloc>()..add(const LoadStockAlertsEvent()),
      child: const StockAlertsListener(
        child: Scaffold(
          appBar: CustomAppBar(title: 'stock_alerts.title'),
          body: StockAlertsBody(),
        ),
      ),
    );
  }
}
