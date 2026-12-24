import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';

/// "+ منتج جديد" — `Products.FullAccess`.
class ProductsAddFab extends StatelessWidget {
  const ProductsAddFab({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canManageProducts) {
      return const SizedBox.shrink();
    }

    return FloatingActionButton.extended(
      heroTag: 'products-add',
      backgroundColor: AppColors.mainAppColor,
      onPressed: () => context.push(AppRouter.productCreate),
      icon: Icon(Icons.add, size: 22.sp, color: Colors.white),
      label: Text('products.add_short'.tr(), style: AppTextTheme.buttonSmall),
    );
  }
}
