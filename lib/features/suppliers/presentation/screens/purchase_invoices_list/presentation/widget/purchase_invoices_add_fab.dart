import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../shared/new_purchase_invoice_sheet.dart';

/// "+ فاتورة" — بيسأل مخزنية ولا مباشرة. محتاج `PurchaseInvoices.FullAccess`.
class PurchaseInvoicesAddFab extends StatelessWidget {
  const PurchaseInvoicesAddFab({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canManagePurchaseInvoices) {
      return const SizedBox.shrink();
    }

    return FloatingActionButton.extended(
      heroTag: 'purchase-invoices-add',
      backgroundColor: AppColors.mainAppColor,
      onPressed: () => NewPurchaseInvoiceSheet.show(context),
      icon: Icon(Icons.add, size: 22.sp, color: Colors.white),
      label: Text(
        'purchase_invoices.add_short'.tr(),
        style: AppTextTheme.buttonSmall,
      ),
    );
  }
}
