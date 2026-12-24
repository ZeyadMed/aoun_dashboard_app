import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../representatives/presentation/shared/paged_search_body.dart';
import '../../../../../models/category_model.dart';
import '../../../../shared/logic/category_actions_bloc.dart';
import '../logic/categories_list_bloc.dart';
import '../widget/categories_add_fab.dart';
import '../widget/categories_listener.dart';
import '../widget/category_tile.dart';

/// التصنيفات — `Products.View`. الضغط على التصنيف بيفتح منتجاته، والقايمة
/// جنبه فيها تعديل وحذف (`Products.FullAccess`).
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewProducts) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'categories.title'),
        body: NoPermissionView(),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<CategoriesListBloc>(
          create: (_) =>
              getIt<CategoriesListBloc>()..add(const LoadPageEvent()),
        ),
        BlocProvider<CategoryActionsBloc>(
          create: (_) => getIt<CategoryActionsBloc>(),
        ),
      ],
      child: const _CategoriesView(),
    );
  }
}

class _CategoriesView extends StatelessWidget {
  const _CategoriesView();

  @override
  Widget build(BuildContext context) {
    return CategoriesListener(
      child: Scaffold(
        appBar: const CustomAppBar(title: 'categories.title'),
        floatingActionButton: const CategoriesAddFab(),
        body: Column(
          children: [
            PagedSearchToolbar<CategoriesListBloc>(
              hintText: 'categories.search_hint'.tr(),
            ),
            Expanded(
              child: PagedSearchBody<CategoriesListBloc, ProductCategory>(
                emptyTitle: 'categories.empty_title'.tr(),
                emptySubtitle: 'categories.empty_sub'.tr(),
                emptyIcon: Icons.category_outlined,
                loadingHeight: 56,
                bottomPadding: 96,
                itemBuilder: (context, category) => CategoryTile(
                  category: category,
                  onTap: () => context.push(
                    AppRouter.productsPath(categoryId: category.id),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
