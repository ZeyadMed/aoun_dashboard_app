import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/widgets/widgets.dart';
import 'logic/supplier_actions_bloc.dart';

/// ديالوج تأكيد حذف المورد، وبعد التأكيد بيبعت الحذف لـ
/// [SupplierActionsBloc] اللي فوق في الشجرة.
abstract final class SupplierDeleteDialog {
  const SupplierDeleteDialog._();

  static Future<void> show(
    BuildContext context, {
    required int supplierId,
    required String name,
  }) async {
    final bloc = context.read<SupplierActionsBloc>();
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'suppliers.delete_title'.tr(),
      message: 'suppliers.delete_body'.tr(namedArgs: {'name': name}),
      confirmLabel: 'common.delete'.tr(),
    );
    if (confirmed) bloc.add(DeleteSupplierEvent(supplierId));
  }
}
