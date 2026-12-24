import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../shared/direct/direct_boxes.dart';
import '../../../../shared/direct/direct_fields.dart';
import '../../../../shared/direct/direct_select.dart';
import '../../../../shared/fields_row.dart';
import '../../../direct_contract/presentation/widget/direct_lookup_options.dart';
import 'direct_invoice_controller.dart';
import 'direct_invoice_item_card.dart';

/// محتوى الفاتورة: الملاحظة، المورد، التاريخ، الأصناف، الدفع، والملخص.
class DirectInvoiceForm extends StatelessWidget {
  const DirectInvoiceForm({super.key, required this.controller});

  final DirectInvoiceController controller;

  @override
  Widget build(BuildContext context) {
    final lookups = context.directLookups;
    final c = controller;
    final hasPaid = c.paidValue > 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14.h,
      children: [
        DirectAccentBox(
          color: AppColors.bgSecondary,
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          child: Text(
            'direct_invoice.note'.tr(),
            style: AppTextTheme.caption.copyWith(
              fontSize: 11.sp,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        DirectSelectField(
          label: 'direct_contract.field.supplier'.tr(),
          required: true,
          options: DirectLookupOptions.items(lookups.suppliers),
          selectedId: c.supplierId,
          placeholder: 'direct_invoice.choose_supplier'.tr(),
          searchHint: 'direct_contract.search_supplier'.tr(),
          errorText: c.visibleSupplierError,
          onSelected: c.setSupplier,
        ),
        DirectDateField(
          label: 'direct_invoice.date'.tr(),
          required: true,
          value: c.invoiceDate,
          formatted: AppFormat.date(c.invoiceDate),
          onChanged: c.setDate,
        ),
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
            DirectOutlineButton(
              label: 'direct_invoice.add_item'.tr(),
              color: AppColors.mainAppColor,
              onPressed: c.addLine,
            ),
          ],
        ),
        for (var i = 0; i < c.lines.length; i++)
          DirectInvoiceItemCard(
            key: c.lines[i].key,
            controller: c,
            line: c.lines[i],
            index: i,
          ),
        DirectSelectField(
          label: 'direct_invoice.treasury'.tr(),
          required: hasPaid,
          note: hasPaid ? null : 'direct_invoice.treasury_note'.tr(),
          options: DirectLookupOptions.treasuries(lookups),
          selectedId: c.treasuryId,
          placeholder: 'direct_invoice.choose_treasury'.tr(),
          searchHint: 'direct_contract.search_treasury'.tr(),
          noneLabel: 'direct_invoice.choose_treasury'.tr(),
          errorText: c.visibleTreasuryError,
          onSelected: c.setTreasury,
        ),
        FieldsRow(
          children: [
            DirectTextField(
              label: 'direct_invoice.paid_now'.tr(),
              controller: c.paid,
              hint: '0.00',
              ltr: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: AppInputFormatters.decimal(),
              errorText: c.visiblePaidError,
            ),
            DirectReadOnlyField(
              label: 'direct_invoice.remaining'.tr(),
              value: AppFormat.money(c.remaining),
              color: AppColors.error,
            ),
          ],
        ),
        DirectTextField(
          label: 'direct_contract.field.notes'.tr(),
          note: 'direct_contract.optional'.tr(),
          controller: c.notes,
          maxLines: 2,
        ),
        DirectSummaryBox(
          children: [
            DirectSummaryRow(
              label: 'direct_invoice.subtotal'.tr(),
              value: AppFormat.money(c.subtotal),
            ),
            DirectSummaryRow(
              label: 'direct_invoice.discount_total'.tr(),
              value: '− ${AppFormat.money(c.discount)}',
              color: AppColors.error,
            ),
            DirectSummaryRow(
              label: 'direct_invoice.total'.tr(),
              value: AppFormat.money(c.grandTotal),
              divider: true,
              weight: FontWeight.w700,
              color: AppColors.mainAppColor,
            ),
          ],
        ),
      ],
    );
  }
}
