import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/purchase_invoice_model.dart';
import '../../../../shared/logic/purchase_invoice_actions_bloc.dart';
import 'confirm_draft_sheet.dart';
import 'invoice_payment_sheet.dart';

/// الأزرار تحت حسب الحالة:
/// - مسودة: "تأكيد الفاتورة" و"تعديل" (`Suppliers.FullAccess`).
/// - مؤكدة لسه عليها متبقي: "تسجيل دفعة" (`PurchaseInvoices.FullAccess`).
/// - مدفوعة: Badge "مدفوعة بالكامل".
class PurchaseInvoiceBottomActions extends StatelessWidget {
  const PurchaseInvoiceBottomActions({super.key, required this.invoice});

  final PurchaseInvoiceDetails invoice;

  Future<void> _confirm(BuildContext context) async {
    final bloc = context.read<PurchaseInvoiceActionsBloc>();
    if (invoice.paidAmount > 0) {
      final treasuryId = await ConfirmDraftSheet.show(context, invoice: invoice);
      if (treasuryId != null) {
        bloc.add(ConfirmPurchaseInvoiceEvent(invoice.id, treasuryId: treasuryId));
      }
      return;
    }

    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'purchase_invoices.confirm_title'.tr(),
      message: invoice.isDirect || invoice.warehouseName.isEmpty
          ? 'purchase_invoices.confirm_body'.tr()
          : 'purchase_invoices.confirm_stock_body'.tr(
              namedArgs: {'warehouse': invoice.warehouseName},
            ),
      confirmLabel: 'common.confirm'.tr(),
      color: AppColors.mainAppColor,
    );
    if (confirmed) bloc.add(ConfirmPurchaseInvoiceEvent(invoice.id));
  }

  @override
  Widget build(BuildContext context) {
    final permissions = getIt<PermissionsService>();
    final children = <Widget>[];

    if (invoice.isDraft && permissions.canManageSuppliers) {
      children.add(
        Expanded(
          flex: 2,
          child: BlocBuilder<PurchaseInvoiceActionsBloc,
              PurchaseInvoiceActionsState>(
            buildWhen: (p, c) => p.status != c.status,
            builder: (context, state) => AppSubmitButton(
              label: 'purchase_invoices.confirm_action'.tr(),
              icon: Icons.check_circle_outline,
              loading: state.status == Status.loading &&
                  state.data == PurchaseInvoiceAction.confirm,
              onPressed: () => _confirm(context),
            ),
          ),
        ),
      );
      if (invoice.isEditable) {
        children.add(
          Expanded(
            child: OutlinedButton(
              onPressed: () => context.push(
                AppRouter.purchaseInvoiceEditPath(invoice.id),
                extra: invoice,
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: Size.fromHeight(52.h),
                side: const BorderSide(color: AppColors.mainAppColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
              ),
              child: Text(
                'common.edit'.tr(),
                style: AppTextTheme.button.copyWith(color: AppColors.mainAppColor),
              ),
            ),
          ),
        );
      }
    } else if (invoice.status.isPayable &&
        invoice.remainingAmount > 0 &&
        permissions.canManagePurchaseInvoices) {
      children.add(
        Expanded(
          child: AppSubmitButton(
            label: 'purchase_invoices.add_payment'.tr(
              namedArgs: {'amount': AppFormat.money(invoice.remainingAmount)},
            ),
            icon: Icons.payments_outlined,
            onPressed: () => InvoicePaymentSheet.show(context, invoice: invoice),
          ),
        ),
      );
    } else if (invoice.status == PurchaseInvoiceStatus.paid) {
      children.add(
        Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(vertical: 14.h),
            decoration: BoxDecoration(
              color: AppColors.successLight,
              borderRadius: BorderRadius.circular(14.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.verified_outlined, size: 20.sp, color: AppColors.success),
                SizedBox(width: 8.w),
                Text(
                  'purchase_invoices.fully_paid'.tr(),
                  style: AppTextTheme.body1.copyWith(
                    color: AppColors.success,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (children.isEmpty) return const SizedBox.shrink();

    return SafeArea(
      top: false,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: context.contentHorizontalPadding(16.w),
          vertical: 10.h,
        ),
        decoration: const BoxDecoration(
          color: AppColors.bgSecondary,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(spacing: 10.w, children: children),
      ),
    );
  }
}
