import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../contracts/presentation/shared/contract_form_validators.dart';
import '../../../../../../contracts/presentation/shared/fields_row.dart';
import 'invoice_product_field.dart';
import 'purchase_invoice_form_controller.dart';

/// صنف واحد: المنتج (المخزنية: من الكتالوج أو صنف جديد، المباشرة: نص
/// حر)، والكمية والسعر والخصم (مبلغ مش نسبة)، وإجمالي السطر لايف.
class InvoiceItemCard extends StatelessWidget {
  const InvoiceItemCard({
    super.key,
    required this.controller,
    required this.item,
    required this.index,
  });

  final PurchaseInvoiceFormController controller;
  final PurchaseInvoiceItemDraft item;
  final int index;

  String? _validateDiscount(String? text) {
    final value = AppFormat.parseNumber(text);
    if (value == null) return null;
    if (value < 0 || value > item.gross) {
      return 'purchase_invoices.discount_invalid'.tr();
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final canRemove = controller.items.length > 1;
    final line = item.toLine(direct: controller.isDirect);

    return AppFormSection(
      title: 'purchase_invoices.item_n'.tr(namedArgs: {'n': '${index + 1}'}),
      icon: Icons.inventory_2_outlined,
      trailing: canRemove
          ? IconButton(
              tooltip: 'purchase_invoices.remove_item'.tr(),
              onPressed: () => controller.removeItem(item),
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: BoxConstraints(minWidth: 32.r, minHeight: 32.r),
              icon: Icon(Icons.delete_outline, size: 20.sp, color: AppColors.error),
            )
          : null,
      children: [
        if (controller.isDirect)
          AppFormField(
            label: 'purchase_invoices.product_name',
            controller: item.productName,
            required: true,
            validator: ContractFormValidators.required,
            prefixIcon: Icons.shopping_bag_outlined,
          )
        else
          InvoiceProductField(controller: controller, item: item),
        FieldsRow(
          children: [
            AppFormField(
              label: 'purchase_invoices.quantity',
              controller: item.quantity,
              required: true,
              validator: ContractFormValidators.positive,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: AppInputFormatters.decimal(),
            ),
            AppFormField(
              label: 'purchase_invoices.unit_price',
              controller: item.unitPrice,
              required: true,
              validator: ContractFormValidators.nonNegative,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: AppInputFormatters.decimal(),
            ),
          ],
        ),
        AppFormField(
          label: 'purchase_invoices.line_discount_label',
          controller: item.discount,
          validator: _validateDiscount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: AppInputFormatters.decimal(),
          helperText: 'purchase_invoices.discount_hint'.tr(),
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                'purchase_invoices.line_total'.tr(),
                style: AppTextTheme.caption,
              ),
            ),
            Text(
              AppFormat.money(AppFormat.round2(line.lineTotal)),
              style: AppTextTheme.body1.copyWith(
                fontWeight: FontWeight.bold,
                color: line.lineTotal < 0 ? AppColors.error : AppColors.mainAppColor,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
