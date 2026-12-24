import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/widgets.dart';
import '../../models/category_model.dart';
import 'logic/category_actions_bloc.dart';

/// تأكيد حذف التصنيف ("المنتجات اللي تحته مش هتتحذف، هتبقى بدون تصنيف")،
/// وبعد التأكيد بيبعت الحذف لـ [CategoryActionsBloc] اللي فوق في الشجرة.
abstract final class CategoryDeleteDialog {
  const CategoryDeleteDialog._();

  static Future<void> show(
    BuildContext context,
    ProductCategory category,
  ) async {
    final bloc = context.read<CategoryActionsBloc>();
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'categories.delete_title'.tr(),
      message: 'categories.delete_body'.tr(namedArgs: {'name': category.name}),
      confirmLabel: 'common.delete'.tr(),
    );
    if (confirmed) bloc.add(DeleteCategoryEvent(category.id));
  }
}
