import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../contracts/presentation/shared/picker_fields.dart';
import '../../../../../models/category_model.dart';
import '../../../../shared/category_form_sheet.dart';
import '../../../../shared/category_picker_sheet.dart';
import '../../../../shared/logic/categories_bloc.dart';

/// اختيار التصنيف (اختياري)، وفيه "بدون تصنيف" و"➕ تصنيف جديد" — التصنيف
/// الجديد بيتختار تلقائياً بعد حفظه.
class ProductCategoryField extends StatelessWidget {
  const ProductCategoryField({
    super.key,
    required this.selectedId,
    required this.fallbackName,
    required this.onChanged,
  });

  final int? selectedId;

  /// الاسم لحد ما القايمة تتحمّل (التعديل أو تصنيف لسه متضاف).
  final String? fallbackName;
  final ValueChanged<ProductCategory?> onChanged;

  Future<void> _pick(BuildContext context) async {
    final picked = await CategoryPickerSheet.show(
      context,
      selectedId: selectedId,
    );
    if (picked == null || !context.mounted) return;
    if (!picked.create) return onChanged(picked.value);

    final created = await CategoryFormSheet.show(context);
    if (created != null) onChanged(created);
  }

  @override
  Widget build(BuildContext context) {
    final name = context.select<CategoriesBloc, String?>(
      (b) => b.byId(selectedId)?.name,
    );

    return PickerFieldBox(
      label: 'products.category'.tr(),
      value: selectedId == null ? null : (name ?? fallbackName),
      hint: 'products.no_category'.tr(),
      icon: Icons.category_outlined,
      onTap: () => _pick(context),
      onClear: () => onChanged(null),
    );
  }
}
