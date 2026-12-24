import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/purchase_invoice_model.dart';
import '../../../../shared/logic/purchase_invoice_actions_bloc.dart';
import 'delete_purchase_invoice_dialog.dart';

enum _MenuAction { edit, delete }

/// قايمة (⋮): تعديل (`Suppliers.FullAccess`) وحذف
/// (`PurchaseInvoices.FullAccess`). مقفولين للفاتورة المربوطة بعقد.
class PurchaseInvoiceDetailsMenu extends StatelessWidget {
  const PurchaseInvoiceDetailsMenu({super.key, required this.invoice});

  final PurchaseInvoiceDetails invoice;

  @override
  Widget build(BuildContext context) {
    final permissions = getIt<PermissionsService>();
    final canEdit = permissions.canManageSuppliers && invoice.isEditable;
    final canDelete =
        permissions.canManagePurchaseInvoices && !invoice.isLinkedToContract;
    if (!canEdit && !canDelete) return const SizedBox.shrink();

    return BlocBuilder<PurchaseInvoiceActionsBloc, PurchaseInvoiceActionsState>(
      buildWhen: (p, c) =>
          (p.status == Status.loading) != (c.status == Status.loading),
      builder: (context, state) {
        if (state.status == Status.loading) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: SizedBox(
              width: 20.r,
              height: 20.r,
              child: const CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }

        return PopupMenuButton<_MenuAction>(
          icon: Icon(Icons.more_vert, size: 24.sp),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          onSelected: (action) => switch (action) {
            _MenuAction.edit => context.push(
              AppRouter.purchaseInvoiceEditPath(invoice.id),
              extra: invoice,
            ),
            _MenuAction.delete => DeletePurchaseInvoiceDialog.show(
              context,
              invoice: invoice,
            ),
          },
          itemBuilder: (_) => [
            if (canEdit)
              _item(_MenuAction.edit, Icons.edit_outlined, 'common.edit'.tr()),
            if (canDelete)
              _item(
                _MenuAction.delete,
                Icons.delete_outline,
                'common.delete'.tr(),
                color: AppColors.error,
              ),
          ],
        );
      },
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
