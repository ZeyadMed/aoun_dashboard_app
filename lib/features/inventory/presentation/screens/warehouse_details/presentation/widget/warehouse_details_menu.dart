import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/warehouse_model.dart';
import '../../../../shared/logic/warehouse_actions_bloc.dart';
import '../../../../shared/warehouse_delete_flow.dart';
import '../../../../shared/warehouse_form_sheet.dart';
import '../logic/warehouse_details_bloc.dart';

enum _MenuAction { edit, delete }

/// (⋮) في الـ AppBar: تعديل وحذف — `Warehouses.FullAccess`، ومخفي للمندوب.
class WarehouseDetailsMenu extends StatelessWidget {
  const WarehouseDetailsMenu({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canManageWarehouses) {
      return const SizedBox.shrink();
    }

    final warehouse = context.select<WarehouseDetailsBloc, Warehouse?>(
      (b) => b.state.data,
    );
    final busy = context.select<WarehouseActionsBloc, bool>(
      (b) => b.state.status == Status.loading,
    );
    if (warehouse == null) return const SizedBox.shrink();
    if (busy) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: SizedBox.square(
          dimension: 20.r,
          child: const CircularProgressIndicator.adaptive(strokeWidth: 2),
        ),
      );
    }

    return PopupMenuButton<_MenuAction>(
      icon: Icon(Icons.more_vert, size: 22.sp),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      onSelected: (action) => switch (action) {
        _MenuAction.edit => WarehouseFormSheet.show(
          context,
          warehouse: warehouse,
        ),
        _MenuAction.delete => WarehouseDeleteFlow.confirm(context, warehouse),
      },
      itemBuilder: (_) => [
        _item(_MenuAction.edit, Icons.edit_outlined, 'common.edit'.tr()),
        _item(
          _MenuAction.delete,
          Icons.delete_outline,
          'common.delete'.tr(),
          color: AppColors.error,
        ),
      ],
    );
  }

  PopupMenuItem<_MenuAction> _item(
    _MenuAction value,
    IconData icon,
    String label, {
    Color? color,
  }) => PopupMenuItem<_MenuAction>(
    value: value,
    child: Row(
      children: [
        Icon(icon, size: 20.sp, color: color ?? AppColors.textPrimary),
        SizedBox(width: 10.w),
        Text(label, style: AppTextTheme.body2.copyWith(color: color ?? AppColors.textPrimary)),
      ],
    ),
  );
}
