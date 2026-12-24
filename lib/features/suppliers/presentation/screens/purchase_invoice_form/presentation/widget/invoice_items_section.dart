import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import 'invoice_item_card.dart';
import 'purchase_invoice_form_controller.dart';

/// الأصناف: كارت لكل صنف، وزرار "إضافة صنف".
class InvoiceItemsSection extends StatelessWidget {
  const InvoiceItemsSection({super.key, required this.controller});

  final PurchaseInvoiceFormController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final items = controller.items;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12.h,
          children: [
            for (var i = 0; i < items.length; i++)
              InvoiceItemCard(
                // المفتاح بالـ object نفسه عشان الحقول متتلخبطش لما صنف يتشال.
                key: ObjectKey(items[i]),
                controller: controller,
                item: items[i],
                index: i,
              ),
            OutlinedButton.icon(
              onPressed: controller.addItem,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.mainAppColor,
                side: const BorderSide(color: AppColors.mainAppColor),
                minimumSize: Size.fromHeight(44.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              icon: Icon(Icons.add, size: 20.sp),
              label: Text(
                'purchase_invoices.add_item'.tr(),
                style: AppTextTheme.body2.copyWith(
                  color: AppColors.mainAppColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
