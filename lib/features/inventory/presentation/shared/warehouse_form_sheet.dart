import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/service_locator/init/init.dart';
import '../../../../core/widgets/widgets.dart';
import '../../models/warehouse_model.dart';
import 'logic/warehouse_form_bloc.dart';
import 'warehouse_form_view.dart';

/// BottomSheet إضافة مخزن ([warehouse] = `null`) أو تعديله — مخفي للمندوب
/// (السيرفر بيرجعله 403).
///
/// بترجع المخزن بعد الحفظ، و`null` لو اتقفلت من غير حفظ. الملخص والتفاصيل
/// بيتحدّثوا لوحدهم.
abstract final class WarehouseFormSheet {
  const WarehouseFormSheet._();

  static Future<Warehouse?> show(
    BuildContext context, {
    Warehouse? warehouse,
  }) async {
    final saved = await showModalBottomSheet<Warehouse>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider<WarehouseFormBloc>(
        create: (_) => getIt<WarehouseFormBloc>(),
        child: WarehouseFormView(warehouse: warehouse),
      ),
    );

    if (saved != null && context.mounted) {
      AppSnack.success(
        context,
        (warehouse == null ? 'warehouses.created' : 'warehouses.updated').tr(),
      );
    }
    return saved;
  }
}
