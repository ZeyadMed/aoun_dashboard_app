import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../contracts/models/lookup_models.dart';
import '../../../../../../contracts/presentation/shared/logic/contract_lookups_bloc.dart';
import '../../../../../../contracts/presentation/shared/lookup_picker_sheet.dart';
import '../../../../../../contracts/presentation/shared/picker_fields.dart';
import 'purchase_invoice_form_controller.dart';

/// اختيار المنتج بالبحث في الفاتورة المخزنية. لو المستخدم كتب اسم مش
/// موجود، بيظهر "➕ إضافة «الاسم» كصنف جديد" (`productId: 0`) — السيرفر
/// بيربطه بمنتج بنفس الاسم بالظبط لو موجود، وإلا بيضيفه للكتالوج.
class InvoiceProductField extends StatelessWidget {
  const InvoiceProductField({
    super.key,
    required this.controller,
    required this.item,
  });

  final PurchaseInvoiceFormController controller;
  final PurchaseInvoiceItemDraft item;

  Future<void> _pick(BuildContext context) async {
    final picked = await LookupPickerSheet.show(
      context,
      title: 'purchase_invoices.product'.tr(),
      type: LookupType.products,
      selectedId: item.productId == 0 ? null : item.productId,
      createFromQueryLabel: (name) =>
          'purchase_invoices.add_new_product'.tr(namedArgs: {'name': name}),
      onCreateFromQuery: (name) =>
          controller.setItemProduct(item, productId: 0, newName: name),
    );
    if (picked == null) return;
    controller.setItemProduct(item, productId: picked.value?.id);
  }

  @override
  Widget build(BuildContext context) {
    final productId = item.productId;
    final isNew = productId == 0;
    final lookupName = context.select<ContractLookupsBloc, String?>(
      (bloc) => bloc.state.data?.nameOf(LookupType.products, productId),
    );
    final fallback = item.productName.text.trim();
    final name = isNew
        ? item.newProductName
        : lookupName ?? (fallback.isEmpty ? null : fallback);

    return FormField<int>(
      key: ValueKey('product-$productId-${item.newProductName}'),
      initialValue: productId,
      validator: (id) => id == null ? 'common.required_field'.tr() : null,
      builder: (field) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PickerFieldBox(
            label: 'purchase_invoices.product'.tr(),
            value: productId == null ? null : (name ?? '#$productId'),
            hint: 'purchase_invoices.search_product'.tr(),
            icon: Icons.shopping_bag_outlined,
            required: true,
            errorText: field.errorText,
            onTap: () => _pick(context),
          ),
          if (isNew)
            Padding(
              padding: EdgeInsetsDirectional.only(top: 4.h),
              child: Text(
                'purchase_invoices.new_product_hint'.tr(),
                style: AppTextTheme.caption.copyWith(color: AppColors.info),
              ),
            ),
        ],
      ),
    );
  }
}
