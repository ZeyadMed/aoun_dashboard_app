import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/contract_details_model.dart';
import '../../../../../models/lookup_models.dart';
import '../../../../shared/contract_form_validators.dart';
import '../../../../shared/picker_fields.dart';
import 'contract_form_controller.dart';
import 'contract_summary_box.dart';

/// خطوة العقد المباشر: المورد (اختياري)، وفاتورة الشراء بـ Switch.
///
/// الفاتورة بتتبني على السيرفر من أصناف العقد بسعر الشراء، فإجماليها
/// = إجمالي التكلفة. في التعديل، الفاتورة القديمة مينفعش تتشال من هنا،
/// فالـ Switch بيبقى مقفول عليها.
class ContractSupplierStep extends StatelessWidget {
  const ContractSupplierStep({super.key, required this.controller});

  final ContractFormController controller;

  @override
  Widget build(BuildContext context) {
    final withInvoice = controller.withInvoice;
    final existing = controller.existingInvoice;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14.h,
      children: [
        AppFormSection(
          title: 'contracts.section_supplier'.tr(),
          icon: Icons.local_shipping_outlined,
          children: [
            LookupPickerField(
              label: 'contracts.supplier',
              type: LookupType.suppliers,
              icon: Icons.storefront_outlined,
              selectedId: controller.supplierId,
              fallbackName: controller.initial?.supplier?.fullName,
              // الفاتورة لازم يكون ليها مورد.
              required: withInvoice,
              allowNone: !withInvoice,
              helperText: 'contracts.supplier_hint'.tr(),
              onSelected: (supplier) => controller.setSupplier(supplier?.id),
            ),
          ],
        ),
        AppFormSection(
          title: 'contracts.supplier_invoice'.tr(),
          icon: Icons.receipt_outlined,
          trailing: Switch.adaptive(
            value: withInvoice,
            onChanged: existing != null ? null : controller.setWithInvoice,
            activeTrackColor: AppColors.mainAppColor,
          ),
          children: withInvoice
              ? _invoiceFields(existing)
              : [
                  Text(
                    'contracts.invoice_off_hint'.tr(),
                    style: AppTextTheme.caption,
                  ),
                ],
        ),
      ],
    );
  }

  List<Widget> _invoiceFields(ContractSupplierInvoice? existing) {
    final paid = controller.invoicePaidValue;

    return [
      if (existing != null)
        Text(
          'contracts.invoice_existing'.tr(
            namedArgs: {
              'no': existing.invoiceNumber.isEmpty
                  ? '#${existing.id}'
                  : existing.invoiceNumber,
            },
          ),
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.caption.copyWith(color: AppColors.info),
        ),
      ContractSummaryBox(
        children: [
          ContractSummaryRow(
            label: 'contracts.invoice_total'.tr(),
            value: AppFormat.money(controller.totalCost),
            emphasized: true,
          ),
        ],
      ),
      AppFormField(
        label: 'contracts.invoice_paid',
        controller: controller.invoicePaid,
        validator: _validatePaid,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: AppInputFormatters.decimal(),
        helperText: 'contracts.invoice_paid_hint'.tr(),
      ),
      LookupPickerField(
        label: 'contracts.invoice_treasury',
        type: LookupType.treasuries,
        icon: Icons.account_balance_outlined,
        selectedId: controller.invoiceTreasuryId,
        // الخزنة اللي بيطلع منها المدفوع للمورد.
        required: paid > 0,
        allowNone: paid <= 0,
        onSelected: (treasury) => controller.setInvoiceTreasury(treasury?.id),
      ),
      AppFormField(
        label: 'contracts.invoice_notes',
        controller: controller.invoiceNotes,
        maxLines: 2,
      ),
    ];
  }

  /// فاضي = صفر (الفاتورة كلها آجل على المورد).
  String? _validatePaid(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return ContractFormValidators.nonNegative(value) ??
        ContractFormValidators.atMost(
          value,
          controller.totalCost,
          'contracts.validation.invoice_paid_exceeds'.tr(),
        );
  }
}
