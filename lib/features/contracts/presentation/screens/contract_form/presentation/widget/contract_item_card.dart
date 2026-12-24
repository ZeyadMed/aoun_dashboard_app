import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/lookup_models.dart';
import '../../../../shared/contract_form_validators.dart';
import '../../../../shared/fields_row.dart';
import '../../../../shared/picker_fields.dart';
import 'contract_form_controller.dart';

/// صنف واحد في خطوة الأصناف.
///
/// العادي: منتج ومخزن وكمية (السيرفر بيخصم من المخزن). المباشر: اسم
/// وسعر شراء وكمية.
class ContractItemCard extends StatelessWidget {
  const ContractItemCard({
    super.key,
    required this.controller,
    required this.item,
    required this.index,
  });

  final ContractFormController controller;
  final ContractItemDraft item;
  final int index;

  @override
  Widget build(BuildContext context) {
    final canRemove = controller.items.length > 1;

    return AppFormSection(
      title: 'contracts.item_n'.tr(namedArgs: {'n': '${index + 1}'}),
      icon: Icons.inventory_2_outlined,
      trailing: canRemove
          ? IconButton(
              tooltip: 'contracts.remove_item'.tr(),
              onPressed: () => controller.removeItem(item),
              visualDensity: VisualDensity.compact,
              padding: EdgeInsets.zero,
              constraints: BoxConstraints(minWidth: 32.r, minHeight: 32.r),
              icon: Icon(
                Icons.delete_outline,
                size: 20.sp,
                color: AppColors.error,
              ),
            )
          : null,
      children: controller.isDirect ? _directFields() : _warehouseFields(),
    );
  }

  List<Widget> _warehouseFields() {
    // في التعديل، الأسماء بتظهر من العقد لحد ما القوايم تتحمّل.
    final original = controller.initial?.items
        .where((line) => line.productId == item.productId)
        .firstOrNull;
    final warehouseName = controller.initial?.items
        .where((line) => line.warehouseId == item.warehouseId)
        .firstOrNull
        ?.warehouseName;

    return [
      LookupPickerField(
        label: 'contracts.product',
        type: LookupType.products,
        icon: Icons.shopping_bag_outlined,
        selectedId: item.productId,
        fallbackName: original?.productName,
        required: true,
        onSelected: (product) =>
            controller.setItemProduct(item, product?.id),
      ),
      LookupPickerField(
        label: 'contracts.warehouse',
        type: LookupType.warehouses,
        icon: Icons.warehouse_outlined,
        selectedId: item.warehouseId,
        fallbackName: warehouseName,
        required: true,
        onSelected: (warehouse) =>
            controller.setItemWarehouse(item, warehouse?.id),
      ),
      _QuantityField(item: item),
    ];
  }

  List<Widget> _directFields() {
    final cost = item.cost;

    return [
      AppFormField(
        label: 'contracts.product_name',
        controller: item.productName,
        required: true,
        validator: ContractFormValidators.required,
        prefixIcon: Icons.shopping_bag_outlined,
      ),
      FieldsRow(
        children: [
          AppFormField(
            label: 'contracts.purchase_price',
            controller: item.purchasePrice,
            required: true,
            validator: ContractFormValidators.nonNegative,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: AppInputFormatters.decimal(),
          ),
          _QuantityField(item: item),
        ],
      ),
      if (cost > 0)
        Text(
          'contracts.item_cost'.tr(namedArgs: {'amount': AppFormat.money(cost)}),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.caption.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
    ];
  }
}

class _QuantityField extends StatelessWidget {
  const _QuantityField({required this.item});

  final ContractItemDraft item;

  @override
  Widget build(BuildContext context) {
    return AppFormField(
      label: 'contracts.quantity',
      controller: item.quantity,
      required: true,
      validator: ContractFormValidators.positive,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: AppInputFormatters.decimal(),
    );
  }
}
