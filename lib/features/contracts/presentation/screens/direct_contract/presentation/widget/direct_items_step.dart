import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../shared/direct/direct_boxes.dart';
import '../../../../shared/direct/direct_select.dart';
import '../../../direct_supplier_invoice/presentation/widget/direct_invoice_form.dart';
import 'direct_contract_controller.dart';
import 'direct_invoice_card.dart';
import 'direct_item_card.dart';
import 'direct_lookup_options.dart';

/// الخطوة 2. الإنشاء: فورم الفاتورة نفسه، والعقد بياخد منه الأصناف والمورد.
/// التعديل: المورد، كارت الفاتورة، والأصناف (read-only من الفاتورة).
class DirectItemsStep extends StatelessWidget {
  const DirectItemsStep({
    super.key,
    required this.controller,
    required this.onOpenInvoice,
  });

  final DirectContractController controller;

  /// بيفتح شاشة فاتورة المورد (التعديل بس).
  final VoidCallback onOpenInvoice;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final invoiceForm = c.invoiceForm;
    if (invoiceForm != null) return DirectInvoiceForm(controller: invoiceForm);

    final lookups = context.directLookups;
    final items = c.items;
    final error = c.visibleError(DirectField.items);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14.h,
      children: [
        DirectSelectField(
          label: 'direct_contract.field.supplier'.tr(),
          note:
              (c.hasInvoice
                      ? 'direct_contract.from_invoice'
                      : 'direct_contract.optional')
                  .tr(),
          options: DirectLookupOptions.items(lookups.suppliers),
          selectedId: c.supplierId,
          fallbackName: c.supplierFallbackName,
          placeholder: 'direct_contract.choose_supplier_optional'.tr(),
          noneLabel: 'direct_contract.choose_supplier_optional'.tr(),
          searchHint: 'direct_contract.search_supplier'.tr(),
          enabled: !c.hasInvoice,
          onSelected: c.setSupplier,
        ),
        if (c.hasInvoice)
          DirectInvoiceCard(controller: c, onEdit: onOpenInvoice),
        Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: 'direct_contract.field.items'.tr(),
                  children: const [
                    TextSpan(
                      text: ' *',
                      style: TextStyle(color: AppColors.error),
                    ),
                  ],
                ),
                style: AppTextTheme.body2.copyWith(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (!c.hasInvoice)
              DirectInvoiceButton(
                label: 'direct_contract.add_invoice'.tr(),
                onPressed: onOpenInvoice,
              ),
          ],
        ),
        for (var i = 0; i < items.length; i++)
          DirectItemCard(
            key: ValueKey('item-$i-${items[i].productName}'),
            index: i,
            item: items[i],
            onRemove: items.length > 1 ? () => c.removeItem(i) : null,
          ),
        if (error != null)
          Text(
            error,
            style: AppTextTheme.caption.copyWith(
              color: AppColors.error,
              fontSize: 11.sp,
            ),
          ),
        if (items.length > 1)
          Wrap(
            spacing: 16.w,
            runSpacing: 4.h,
            children: [
              _Total(
                'direct_contract.total_quantity'.tr(
                  namedArgs: {
                    'value': AppFormat.quantity(
                      items.fold<num>(0, (sum, i) => sum + i.quantity),
                    ),
                  },
                ),
              ),
              _Total(
                'direct_contract.total_cost_inline'.tr(
                  namedArgs: {
                    'value': AppFormat.money(
                      items.fold<num>(0, (sum, i) => sum + i.total),
                    ),
                  },
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _Total extends StatelessWidget {
  const _Total(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextTheme.caption.copyWith(
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
