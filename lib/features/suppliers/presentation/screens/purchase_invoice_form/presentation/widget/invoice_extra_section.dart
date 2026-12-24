import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import 'purchase_invoice_form_controller.dart';

/// الملاحظات، و(للمخزنية) "خيارات متقدمة": ترحيل المخزون تلقائياً.
class InvoiceExtraSection extends StatelessWidget {
  const InvoiceExtraSection({super.key, required this.controller});

  final PurchaseInvoiceFormController controller;

  @override
  Widget build(BuildContext context) {
    return AppFormSection(
      title: 'purchase_invoices.notes'.tr(),
      icon: Icons.notes_outlined,
      children: [
        AppFormField(
          label: 'purchase_invoices.notes',
          controller: controller.notes,
          maxLines: 3,
          keyboardType: TextInputType.multiline,
        ),
        if (!controller.isDirect)
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: EdgeInsets.zero,
              title: Text(
                'purchase_invoices.advanced'.tr(),
                style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.w600),
              ),
              children: [
                ListenableBuilder(
                  listenable: controller,
                  builder: (context, _) => SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    activeTrackColor: AppColors.mainAppColor,
                    value: controller.autoPostInventory,
                    onChanged: (v) =>
                        controller.update(() => controller.autoPostInventory = v),
                    title: Text(
                      'purchase_invoices.auto_post_inventory'.tr(),
                      style: AppTextTheme.body2,
                    ),
                    subtitle: Text(
                      'purchase_invoices.auto_post_inventory_hint'.tr(),
                      style: AppTextTheme.caption,
                    ),
                  ),
                ),
                SizedBox(height: 4.h),
              ],
            ),
          ),
      ],
    );
  }
}
