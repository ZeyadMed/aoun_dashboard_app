import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/supplier_model.dart';
import '../../../../shared/supplier_delete_dialog.dart';
import '../../../../shared/supplier_form_sheet.dart';

enum _MenuAction { edit, delete }

/// قايمة (⋮) في كارت المورد: تعديل وحذف — محتاجة `Suppliers.FullAccess`.
class SupplierCardMenu extends StatelessWidget {
  const SupplierCardMenu({super.key, required this.supplier});

  final Supplier supplier;

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canManageSuppliers) {
      return SizedBox(width: 10.w);
    }

    return PopupMenuButton<_MenuAction>(
      icon: Icon(Icons.more_vert, size: 22.sp),
      onSelected: (action) => switch (action) {
        _MenuAction.edit => SupplierFormSheet.show(context, supplier: supplier),
        _MenuAction.delete => SupplierDeleteDialog.show(
          context,
          supplierId: supplier.id,
          name: supplier.fullName,
        ),
      },
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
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
