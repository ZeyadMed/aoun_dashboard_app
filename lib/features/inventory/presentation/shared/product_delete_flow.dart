import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/enum/status.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../models/product_model.dart';
import 'logic/product_actions_bloc.dart';

/// حذف المنتج: تأكيد → `DELETE`. لو رجع 409 (المنتج اتستخدم قبل كده)،
/// [ProductActionsListener] بيعرض [showInUse] وفيه "إيقاف المنتج" (`PUT`
/// بنفس البيانات و`isActive=false` ومن غير صورة).
///
/// محتاج [ProductActionsBloc] فوق في الشجرة.
abstract final class ProductDeleteFlow {
  const ProductDeleteFlow._();

  static Future<void> confirm(BuildContext context, Product product) async {
    final bloc = context.read<ProductActionsBloc>();
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'products.delete_title'.tr(),
      message: 'products.delete_body'.tr(namedArgs: {'name': product.name}),
      confirmLabel: 'common.delete'.tr(),
    );
    if (confirmed) bloc.add(DeleteProductEvent(product));
  }

  static Future<void> showInUse(BuildContext context, Product product) async {
    final bloc = context.read<ProductActionsBloc>();
    final deactivate = await AppConfirmDialog.show(
      context,
      title: 'products.in_use_title'.tr(),
      message: 'products.in_use_body'.tr(namedArgs: {'name': product.name}),
      confirmLabel: 'products.deactivate'.tr(),
      color: AppColors.warning,
    );
    if (deactivate) bloc.add(DeactivateProductEvent(product));
  }
}

/// - الحذف نجح → رسالة و[onDeleted] (التفاصيل بتقفل نفسها).
/// - الحذف رجع 409 → ديالوج "إيقاف المنتج".
/// - الإيقاف نجح → رسالة (الشاشات بتتحدّث لوحدها).
/// - أي خطأ تاني → رسالة السيرفر.
class ProductActionsListener extends StatelessWidget {
  const ProductActionsListener({
    super.key,
    required this.child,
    this.onDeleted,
  });

  final Widget child;
  final VoidCallback? onDeleted;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProductActionsBloc, ProductActionsState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: (context, state) {
        final product = state.metadata['product'] as Product?;
        switch (state.status) {
          case Status.success when state.data == ProductAction.delete:
            AppSnack.success(
              context,
              state.metadata['message'] as String? ?? 'products.deleted'.tr(),
            );
            onDeleted?.call();
          case Status.success:
            AppSnack.success(context, 'products.deactivated'.tr());
          case Status.failure
              when state.metadata['conflict'] == true && product != null:
            ProductDeleteFlow.showInUse(context, product);
          case Status.failure:
            AppSnack.error(context, state.errorMessage ?? 'common.error'.tr());
          default:
            break;
        }
      },
      child: child,
    );
  }
}
