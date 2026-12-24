import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/product_model.dart';
import '../logic/products_list_bloc.dart';
import 'product_grid_card.dart';

/// Grid المنتجات بكل حالاتها: تحميل، خطأ، فاضي (عادي أو نتيجة بحث/
/// تصنيف)، وتحميل الصفحات والسحب للتحديث.
///
/// عمودين على الموبايل، و3 على التابلت (4 لو العرض أكبر من 900). ارتفاع
/// الكارت = الصورة (80% من العرض) + جزء النص المحسوب من الخط.
class ProductsGrid extends StatelessWidget {
  const ProductsGrid({super.key});

  Future<void> _refresh(ProductsListBloc bloc) async {
    bloc.add(const LoadPageEvent(reset: false));
    await bloc.stream.firstWhere((s) => s.status != Status.loading);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductsListBloc, PagedState<Product>>(
      builder: (context, state) {
        final bloc = context.read<ProductsListBloc>();
        final items = state.data?.data ?? const <Product>[];

        if (items.isEmpty) {
          return switch (state.status) {
            Status.initial ||
            Status.loading => const AppLoadingListView(height: 120),
            Status.failure => AppErrorView(
              message: state.errorMessage ?? 'common.error'.tr(),
              onRetry: () => bloc.add(const LoadPageEvent()),
            ),
            _ => RefreshIndicator(
              onRefresh: () => _refresh(bloc),
              child: _ScrollableEmpty(
                filtered: bloc.search.isNotEmpty || bloc.categoryId != null,
              ),
            ),
          };
        }

        final showFooter =
            bloc.hasMore ||
            state.status == Status.isLoadingMore ||
            state.status == Status.isLoadingMoreFailure;
        final hPadding = context.contentHorizontalPadding(16.w);

        return RefreshIndicator(
          onRefresh: () => _refresh(bloc),
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) {
              if (n.metrics.extentAfter < 400 &&
                  bloc.hasMore &&
                  state.status != Status.isLoadingMoreFailure) {
                bloc.add(const LoadMorePageEvent());
              }
              return false;
            },
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth - hPadding * 2;
                final columns = width >= 900 ? 4 : (width >= 560 ? 3 : 2);
                final spacing = 12.w;
                final tileWidth = (width - spacing * (columns - 1)) / columns;

                return CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsetsDirectional.fromSTEB(
                        hPadding,
                        4.h,
                        hPadding,
                        showFooter ? 8.h : 96.h,
                      ),
                      sliver: SliverGrid.builder(
                        itemCount: items.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: spacing,
                          mainAxisSpacing: 12.h,
                          mainAxisExtent:
                              tileWidth * 0.8 + ProductGridCard.infoExtent(),
                        ),
                        itemBuilder: (context, i) {
                          final product = items[i];
                          return ProductGridCard(
                            product: product,
                            onTap: () => context.push(
                              AppRouter.productDetailsPath(product.id),
                              extra: product,
                            ),
                          );
                        },
                      ),
                    ),
                    if (showFooter)
                      SliverPadding(
                        padding: EdgeInsets.only(bottom: 96.h),
                        sliver: SliverToBoxAdapter(
                          child: LoadMoreIndicator(
                            failed: state.status == Status.isLoadingMoreFailure,
                            onRetry: () => bloc.add(const LoadMorePageEvent()),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _ScrollableEmpty extends StatelessWidget {
  const _ScrollableEmpty({required this.filtered});

  final bool filtered;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: filtered
              ? AppEmptyView(
                  title: 'representatives.empty_search_title'.tr(),
                  subtitle: 'representatives.empty_search_sub'.tr(),
                  icon: Icons.search_off,
                )
              : AppEmptyView(
                  title: 'products.empty_title'.tr(),
                  subtitle: 'products.empty_sub'.tr(),
                  icon: Icons.inventory_2_outlined,
                ),
        ),
      ),
    );
  }
}
