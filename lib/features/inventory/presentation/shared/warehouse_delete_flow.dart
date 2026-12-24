import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/enum/status.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../models/warehouse_model.dart';
import 'logic/warehouse_actions_bloc.dart';

/// حذف المخزن: تأكيد → `DELETE`. لو رجع 409 (المخزن اتستخدم قبل كده)،
/// [WarehouseActionsListener] بيعرض [showInUse] وفيه "إيقاف المخزن بدل
/// الحذف".
///
/// محتاج [WarehouseActionsBloc] فوق في الشجرة.
abstract final class WarehouseDeleteFlow {
  const WarehouseDeleteFlow._();

  static Future<void> confirm(BuildContext context, Warehouse warehouse) async {
    final bloc = context.read<WarehouseActionsBloc>();
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'warehouses.delete_title'.tr(),
      message: 'warehouses.delete_body'.tr(namedArgs: {'name': warehouse.name}),
      confirmLabel: 'common.delete'.tr(),
    );
    if (confirmed) bloc.add(DeleteWarehouseEvent(warehouse));
  }

  static Future<void> showInUse(
    BuildContext context,
    Warehouse warehouse,
  ) async {
    final bloc = context.read<WarehouseActionsBloc>();
    final deactivate = await AppConfirmDialog.show(
      context,
      title: 'warehouses.in_use_title'.tr(),
      message: 'warehouses.in_use_body'.tr(namedArgs: {'name': warehouse.name}),
      confirmLabel: 'warehouses.deactivate_instead'.tr(),
      color: AppColors.warning,
    );
    if (deactivate) bloc.add(DeactivateWarehouseEvent(warehouse));
  }
}

/// - الحذف نجح → رسالة و[onDeleted] (تفاصيل المخزن بتقفل نفسها).
/// - الحذف رجع 409 → ديالوج "إيقاف المخزن بدل الحذف".
/// - الإيقاف نجح → رسالة (الشاشات بتتحدّث لوحدها).
/// - أي خطأ تاني → رسالة السيرفر.
class WarehouseActionsListener extends StatelessWidget {
  const WarehouseActionsListener({
    super.key,
    required this.child,
    this.onDeleted,
  });

  final Widget child;
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context) {
    return BlocListener<WarehouseActionsBloc, WarehouseActionsState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: (context, state) {
        final warehouse = state.metadata['warehouse'] as Warehouse?;
        switch (state.status) {
          case Status.success when state.data == WarehouseAction.delete:
            AppSnack.success(
              context,
              state.metadata['message'] as String? ?? 'warehouses.deleted'.tr(),
            );
            onDeleted?.call();
          case Status.success:
            AppSnack.success(context, 'warehouses.deactivated'.tr());
          case Status.failure
              when state.metadata['conflict'] == true && warehouse != null:
            WarehouseDeleteFlow.showInUse(context, warehouse);
          case Status.failure:
            AppSnack.error(context, state.errorMessage ?? 'common.error'.tr());
          default:
            break;
        }
      },
      child: child,
    );
  }
}
