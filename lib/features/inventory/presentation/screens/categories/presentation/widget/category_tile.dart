import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/category_model.dart';
import '../../../../shared/category_delete_dialog.dart';
import '../../../../shared/category_form_sheet.dart';
import '../../../../shared/inventory_card.dart';

enum _MenuAction { edit, delete }

/// تصنيف في الليستة: الاسم، والضغط بيفتح منتجاته، و(⋮) فيها تعديل وحذف.
class CategoryTile extends StatelessWidget {
  const CategoryTile({super.key, required this.category, required this.onTap});

  final ProductCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final canManage = getIt<PermissionsService>().canManageProducts;

    return InventoryCard(
      onTap: onTap,
      padding: EdgeInsetsDirectional.fromSTEB(14.w, 6.h, 4.w, 6.h),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8.r),
            decoration: BoxDecoration(
              color: AppColors.mainLight,
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(
              Icons.category_outlined,
              size: 20.sp,
              color: AppColors.mainAppColor,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              category.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
          if (canManage)
            PopupMenuButton<_MenuAction>(
              icon: Icon(Icons.more_vert, size: 22.sp),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
              onSelected: (action) => switch (action) {
                _MenuAction.edit => CategoryFormSheet.show(
                  context,
                  category: category,
                ),
                _MenuAction.delete => CategoryDeleteDialog.show(
                  context,
                  category,
                ),
              },
              itemBuilder: (_) => [
                _item(
                  _MenuAction.edit,
                  Icons.edit_outlined,
                  'common.edit'.tr(),
                ),
                _item(
                  _MenuAction.delete,
                  Icons.delete_outline,
                  'common.delete'.tr(),
                  color: AppColors.error,
                ),
              ],
            )
          else
            Padding(
              padding: EdgeInsetsDirectional.only(end: 10.w),
              child: Icon(
                Icons.chevron_left_rounded,
                size: 22.sp,
                color: AppColors.textHint,
              ),
            ),
        ],
      ),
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
