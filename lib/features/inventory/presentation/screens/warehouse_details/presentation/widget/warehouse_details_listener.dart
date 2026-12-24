import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../representatives/presentation/shared/paged_search_body.dart';
import '../../../../../models/inventory_model.dart';
import '../../../../shared/warehouse_delete_flow.dart';
import '../../../inventory/presentation/logic/inventory_bloc.dart';

/// الحذف نجح → الشاشة بتقفل. الحذف رجع 409 → "إيقاف المخزن بدل الحذف".
/// التحديث فشل والجرد القديم ظاهر → SnackBar.
class WarehouseDetailsListener extends StatelessWidget {
  const WarehouseDetailsListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return WarehouseActionsListener(
      onDeleted: () {
        if (context.canPop()) context.pop();
      },
      child: PagedSearchListener<InventoryBloc, InventoryRow>(child: child),
    );
  }
}
