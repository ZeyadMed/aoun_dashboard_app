import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../contracts/models/lookup_models.dart';
import '../../../../../../contracts/presentation/shared/fields_row.dart';
import '../../../../../../contracts/presentation/shared/logic/contract_lookups_bloc.dart';
import '../../../../../../contracts/presentation/shared/picker_fields.dart';
import '../../../../shared/supplier_form_sheet.dart';
import 'purchase_invoice_form_controller.dart';

/// المورد (بحث و"+ مورد جديد")، والمخزن (المخزنية بس)، والتواريخ.
class InvoiceGeneralSection extends StatelessWidget {
  const InvoiceGeneralSection({super.key, required this.controller});

  final PurchaseInvoiceFormController controller;

  /// المورد الجديد بيتختار في الفاتورة تلقائياً بعد الحفظ.
  Future<void> _addSupplier(BuildContext context) async {
    final lookups = context.read<ContractLookupsBloc>();
    final saved = await SupplierFormSheet.show(context);
    if (saved == null) return;
    controller.setSupplier(saved.id, name: saved.fullName);
    lookups.add(
      const LoadContractLookupsEvent({LookupType.suppliers}, refresh: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canAddSupplier = getIt<PermissionsService>().canManageSuppliers;

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => AppFormSection(
        title: 'purchase_invoices.section_general'.tr(),
        icon: Icons.description_outlined,
        children: [
          LookupPickerField(
            label: 'purchase_invoices.supplier',
            type: LookupType.suppliers,
            icon: Icons.store_outlined,
            selectedId: controller.supplierId,
            fallbackName: controller.supplierName,
            required: true,
            createLabel: canAddSupplier ? 'suppliers.add_new'.tr() : null,
            onCreate: canAddSupplier ? () => _addSupplier(context) : null,
            onSelected: (supplier) =>
                controller.setSupplier(supplier?.id, name: supplier?.name),
          ),
          if (canAddSupplier)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => _addSupplier(context),
                icon: Icon(Icons.person_add_alt_1_outlined, size: 18.sp),
                label: Text(
                  'suppliers.add_new'.tr(),
                  style: AppTextTheme.caption.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          if (!controller.isDirect)
            LookupPickerField(
              label: 'purchase_invoices.warehouse',
              type: LookupType.warehouses,
              icon: Icons.warehouse_outlined,
              selectedId: controller.warehouseId,
              fallbackName: controller.warehouseName,
              required: true,
              onSelected: (w) => controller.update(() {
                controller.warehouseId = w?.id;
                controller.warehouseName = w?.name;
              }),
            ),
          FieldsRow(
            children: [
              DatePickerField(
                label: 'purchase_invoices.invoice_date',
                value: controller.invoiceDate,
                required: true,
                onChanged: (d) =>
                    controller.update(() => controller.invoiceDate = d),
              ),
              _DueDateField(controller: controller),
            ],
          ),
        ],
      ),
    );
  }
}

/// تاريخ الاستحقاق — اختياري وينفع يتمسح.
class _DueDateField extends StatelessWidget {
  const _DueDateField({required this.controller});

  final PurchaseInvoiceFormController controller;

  Future<void> _pick(BuildContext context) async {
    final first = controller.invoiceDate;
    final current = controller.dueDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: current == null || current.isBefore(first) ? first : current,
      firstDate: first,
      lastDate: DateTime(first.year + 5),
    );
    if (picked != null) controller.update(() => controller.dueDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    final due = controller.dueDate;
    return PickerFieldBox(
      label: 'purchase_invoices.due_date'.tr(),
      value: due == null ? null : AppFormat.date(due),
      hint: 'purchase_invoices.no_due_date'.tr(),
      icon: Icons.event_available_outlined,
      onTap: () => _pick(context),
      onClear: () => controller.update(() => controller.dueDate = null),
    );
  }
}
