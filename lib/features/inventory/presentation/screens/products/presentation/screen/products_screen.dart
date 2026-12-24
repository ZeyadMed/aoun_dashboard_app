import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../representatives/presentation/shared/paged_search_body.dart';
import '../../../../../models/product_model.dart';
import '../../../../shared/logic/categories_bloc.dart';
import '../logic/products_list_bloc.dart';
import '../widget/products_add_fab.dart';
import '../widget/products_category_chips.dart';
import '../widget/products_grid.dart';

/// المنتجات — `Products.View` (كل الأدوار، ومش متفلترة للمندوب).
///
/// فوق: البحث وشريط التصنيفات. تحت: Grid بعمودين (3-4 على التابلت).
class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key, this.categoryId});

  /// التصنيف المختار من الأول (من شاشة التصنيفات).
  final int? categoryId;

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewProducts) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'products.title'),
        body: NoPermissionView(),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<ProductsListBloc>(
          create: (_) =>
              getIt<ProductsListBloc>(param1: categoryId)
                ..add(const LoadPageEvent()),
        ),
        BlocProvider<CategoriesBloc>(
          create: (_) =>
              getIt<CategoriesBloc>()..add(const LoadCategoriesEvent()),
        ),
      ],
      child: const _ProductsView(),
    );
  }
}

class _ProductsView extends StatelessWidget {
  const _ProductsView();

  @override
  Widget build(BuildContext context) {
    return PagedSearchListener<ProductsListBloc, Product>(
      child: Scaffold(
        appBar: CustomAppBar(
          title: 'products.title',
          actions: [
            IconButton(
              tooltip: 'categories.title'.tr(),
              onPressed: () => context.push(AppRouter.categories),
              icon: Icon(Icons.category_outlined, size: 24.sp),
            ),
          ],
        ),
        floatingActionButton: const ProductsAddFab(),
        body: Column(
          children: [
            PagedSearchToolbar<ProductsListBloc>(
              hintText: 'products.search_hint'.tr(),
            ),
            const ProductsCategoryChips(),
            SizedBox(height: 8.h),
            const Expanded(child: ProductsGrid()),
          ],
        ),
      ),
    );
  }
}
