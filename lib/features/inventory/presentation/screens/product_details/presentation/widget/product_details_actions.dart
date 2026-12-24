import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../models/product_model.dart';
import '../../../../shared/logic/product_actions_bloc.dart';
import '../../../../shared/product_delete_flow.dart';
import '../logic/product_details_bloc.dart';

/// تعديل وحذف في الـ AppBar — `Products.FullAccess`.
class ProductDetailsActions extends StatelessWidget {
  const ProductDetailsActions({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canManageProducts) {
      return const SizedBox.shrink();
    }

    final product = context.select<ProductDetailsBloc, Product?>(
      (b) => b.state.data,
    );
    final busy = context.select<ProductActionsBloc, bool>(
      (b) => b.state.status == Status.loading,
    );
    if (product == null) return const SizedBox.shrink();

    if (busy) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: SizedBox.square(
          dimension: 20.r,
          child: const CircularProgressIndicator.adaptive(strokeWidth: 2),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'common.edit'.tr(),
          onPressed: () => context.push(
            AppRouter.productEditPath(product.id),
            extra: product,
          ),
          icon: Icon(Icons.edit_outlined, size: 22.sp),
        ),
        IconButton(
          tooltip: 'common.delete'.tr(),
          onPressed: () => ProductDeleteFlow.confirm(context, product),
          icon: Icon(Icons.delete_outline, size: 22.sp, color: AppColors.error),
        ),
      ],
    );
  }
}
