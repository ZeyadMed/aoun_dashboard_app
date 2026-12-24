import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../shared/warehouse_form_sheet.dart';

/// "+ مخزن جديد" — `Warehouses.FullAccess`، ومخفي للمندوب.
class WarehousesAddFab extends StatelessWidget {
  const WarehousesAddFab({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canManageWarehouses) {
      return const SizedBox.shrink();
    }

    return FloatingActionButton.extended(
      heroTag: 'warehouses-add',
      backgroundColor: AppColors.mainAppColor,
      onPressed: () => WarehouseFormSheet.show(context),
      icon: Icon(Icons.add, size: 22.sp, color: Colors.white),
      label: Text('warehouses.add_short'.tr(), style: AppTextTheme.buttonSmall),
    );
  }
}
