import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/service_locator/init/init.dart';
import '../../../../core/widgets/widgets.dart';
import '../../models/supplier_model.dart';
import 'logic/supplier_form_bloc.dart';
import 'supplier_form_view.dart';

/// BottomSheet إضافة مورد ([supplier] = `null`) أو تعديله.
///
/// بترجع المورد بعد الحفظ (عشان فورم الفاتورة يختاره تلقائياً)، و`null`
/// لو اتقفلت من غير حفظ. الليستات وكشف الحساب بيتحدّثوا لوحدهم.
abstract final class SupplierFormSheet {
  const SupplierFormSheet._();

  static Future<Supplier?> show(BuildContext context, {Supplier? supplier}) async {
    final saved = await showModalBottomSheet<Supplier>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider<SupplierFormBloc>(
        create: (_) => getIt<SupplierFormBloc>(),
        child: SupplierFormView(supplier: supplier),
      ),
    );

    if (saved != null && context.mounted) {
      AppSnack.success(
        context,
        (supplier == null ? 'suppliers.created' : 'suppliers.updated').tr(),
      );
    }
    return saved;
  }
}
