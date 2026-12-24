import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../contracts/models/lookup_models.dart';
import '../../../../../models/supplier_statement_model.dart';
import '../../../../shared/new_purchase_invoice_sheet.dart';
import '../../../../shared/supplier_payment_sheet.dart';

/// "💵 دفع للمورد" (disabled لو مفيش متبقي)، و"+ فاتورة شراء" والمورد
/// متحدد فيها مسبقاً.
class SupplierStatementActions extends StatelessWidget {
  const SupplierStatementActions({super.key, required this.statement});

  final SupplierStatement statement;

  @override
  Widget build(BuildContext context) {
    final permissions = getIt<PermissionsService>();
    final supplier = statement.supplier;
    final remaining = statement.summary.totalRemaining;
    final canPay = permissions.canManageSuppliers;
    final canInvoice = permissions.canManagePurchaseInvoices;
    if (!canPay && !canInvoice) return const SizedBox.shrink();

    return Row(
      spacing: 10.w,
      children: [
        if (canPay)
          Expanded(
            child: FilledButton.icon(
              onPressed: remaining > 0
                  ? () => SupplierPaymentSheet.show(
                      context,
                      supplierId: supplier.id,
                      supplierName: supplier.fullName,
                      outstanding: remaining,
                    )
                  : null,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.mainAppColor,
                minimumSize: Size.fromHeight(46.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              icon: Icon(Icons.payments_outlined, size: 20.sp),
              label: Text(
                'suppliers.pay'.tr(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.buttonSmall,
              ),
            ),
          ),
        if (canInvoice)
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => NewPurchaseInvoiceSheet.show(
                context,
                supplier: LookupItem(id: supplier.id, name: supplier.fullName),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.mainAppColor,
                side: const BorderSide(color: AppColors.mainAppColor),
                minimumSize: Size.fromHeight(46.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              icon: Icon(Icons.add, size: 20.sp),
              label: Text(
                'suppliers.new_invoice'.tr(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.buttonSmall.copyWith(
                  color: AppColors.mainAppColor,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
