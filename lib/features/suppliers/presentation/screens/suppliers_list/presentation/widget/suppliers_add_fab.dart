import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../shared/supplier_form_sheet.dart';

/// "+ مورد" — محتاج `Suppliers.FullAccess`.
class SuppliersAddFab extends StatelessWidget {
  const SuppliersAddFab({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canManageSuppliers) {
      return const SizedBox.shrink();
    }

    return FloatingActionButton.extended(
      heroTag: 'suppliers-add',
      backgroundColor: AppColors.mainAppColor,
      onPressed: () => SupplierFormSheet.show(context),
      icon: Icon(Icons.add, size: 22.sp, color: Colors.white),
      label: Text(
        'suppliers.add_short'.tr(),
        style: AppTextTheme.buttonSmall,
      ),
    );
  }
}
