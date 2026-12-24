import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/supplier_statement_model.dart';
import '../../../../shared/logic/supplier_actions_bloc.dart';
import '../../../../shared/supplier_payment_sheet.dart';

/// الدفعات المباشرة للمورد، وفيها تعديل وحذف حسب `canEdit` و`canDelete`.
class StatementPaymentsTab extends StatelessWidget {
  const StatementPaymentsTab({super.key, required this.statement});

  final SupplierStatement statement;

  @override
  Widget build(BuildContext context) {
    final payments = statement.payments;
    if (payments.isEmpty) {
      return SliverToBoxAdapter(
        child: AppEmptyView(
          title: 'suppliers.no_payments'.tr(),
          subtitle: 'suppliers.no_payments_sub'.tr(),
          icon: Icons.payments_outlined,
        ),
      );
    }

    return SliverList.separated(
      itemCount: payments.length,
      separatorBuilder: (_, _) => SizedBox(height: 10.h),
      itemBuilder: (context, index) =>
          _PaymentCard(statement: statement, payment: payments[index]),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({required this.statement, required this.payment});

  final SupplierStatement statement;
  final StatementPayment payment;

  Future<void> _delete(BuildContext context) async {
    final bloc = context.read<SupplierActionsBloc>();
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'suppliers.delete_payment_title'.tr(),
      message: 'suppliers.delete_payment_body'.tr(
        namedArgs: {'amount': AppFormat.money(payment.amount)},
      ),
      confirmLabel: 'common.delete'.tr(),
    );
    if (confirmed) {
      bloc.add(
        DeleteSupplierPaymentEvent(statement.supplier.id, voucherId: payment.id),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final canManage = getIt<PermissionsService>().canManageSuppliers;
    final notes = payment.notes;

    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(12.w, 10.h, 4.w, 10.h),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40.r,
            height: 40.r,
            decoration: const BoxDecoration(
              color: AppColors.successLight,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.payments_outlined, size: 20.sp, color: AppColors.success),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppFormat.money(payment.amount),
                  style: AppTextTheme.body1.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.success,
                  ),
                ),
                Tooltip(
                  message: payment.voucherNumber,
                  child: Text(
                    '${payment.shortVoucherNumber} · ${AppFormat.date(payment.date)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.caption,
                  ),
                ),
                if (payment.treasuryName != null)
                  Text(
                    payment.treasuryName!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.caption,
                  ),
                if (notes != null)
                  Text(
                    notes,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                  ),
              ],
            ),
          ),
          if (canManage && payment.canEdit)
            IconButton(
              tooltip: 'common.edit'.tr(),
              onPressed: () => SupplierPaymentSheet.show(
                context,
                supplierId: statement.supplier.id,
                supplierName: statement.supplier.fullName,
                outstanding: statement.summary.totalRemaining,
                payment: payment,
              ),
              icon: Icon(Icons.edit_outlined, size: 20.sp),
            ),
          if (canManage && payment.canDelete)
            IconButton(
              tooltip: 'common.delete'.tr(),
              onPressed: () => _delete(context),
              icon: Icon(Icons.delete_outline, size: 20.sp, color: AppColors.error),
            ),
        ],
      ),
    );
  }
}
