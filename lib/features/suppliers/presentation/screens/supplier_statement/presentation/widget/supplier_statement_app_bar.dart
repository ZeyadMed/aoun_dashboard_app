import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/supplier_model.dart';
import '../../../../shared/logic/supplier_actions_bloc.dart';
import '../../../../shared/supplier_delete_dialog.dart';
import '../../../../shared/supplier_form_sheet.dart';

/// AppBar ثابت فيه اسم المورد، وزرار تعديل وزرار حذف
/// (`Suppliers.FullAccess`).
class SupplierStatementAppBar extends StatelessWidget {
  const SupplierStatementAppBar({super.key, this.supplier});

  /// `null` أثناء أول تحميل.
  final Supplier? supplier;

  @override
  Widget build(BuildContext context) {
    final s = supplier;
    final canManage = getIt<PermissionsService>().canManageSuppliers;

    return SliverAppBar(
      pinned: true,
      systemOverlayStyle: AppBarTitle.overlayStyle(context),
      backgroundColor: AppColors.bgPrimary,
      surfaceTintColor: Colors.transparent,
      foregroundColor: AppColors.mainAppColor,
      centerTitle: true,
      title: AppBarTitle(
        s?.fullName ?? 'suppliers.statement_title'.tr(),
        style: AppTextTheme.h4,
      ),
      actions: [
        if (s != null && canManage) ...[
          IconButton(
            tooltip: 'common.edit'.tr(),
            onPressed: () => SupplierFormSheet.show(context, supplier: s),
            icon: Icon(Icons.edit_outlined, size: 22.sp),
          ),
          BlocBuilder<SupplierActionsBloc, SupplierActionsState>(
            buildWhen: (p, c) => p.status != c.status,
            builder: (context, state) {
              final deleting = state.status == Status.loading &&
                  state.data == SupplierAction.deleteSupplier;
              if (deleting) {
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14.w),
                  child: SizedBox(
                    width: 20.r,
                    height: 20.r,
                    child: const CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              }
              return IconButton(
                tooltip: 'common.delete'.tr(),
                onPressed: () => SupplierDeleteDialog.show(
                  context,
                  supplierId: s.id,
                  name: s.fullName,
                ),
                icon: Icon(
                  Icons.delete_outline,
                  size: 22.sp,
                  color: AppColors.error,
                ),
              );
            },
          ),
        ],
      ],
    );
  }
}
