import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/product_details_bloc.dart';
import 'product_details_image.dart';
import 'product_info_section.dart';
import 'product_stock_card.dart';

/// المحتوى كله جوه scroll، ومحصور في 600 على التابلت. 404 ("المنتج غير
/// موجود" — نص عادي من السيرفر) بيظهر كرسالة خطأ.
class ProductDetailsBody extends StatelessWidget {
  const ProductDetailsBody({super.key});

  Future<void> _refresh(ProductDetailsBloc bloc) async {
    bloc.add(const LoadProductDetailsEvent(reset: false));
    await bloc.stream.firstWhere((s) => s.status != Status.loading);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
      builder: (context, state) {
        final bloc = context.read<ProductDetailsBloc>();
        final product = state.data;

        if (product == null) {
          return state.status == Status.failure
              ? AppErrorView(
                  message: state.errorMessage ?? 'common.error'.tr(),
                  onRetry: () => bloc.add(const LoadProductDetailsEvent()),
                )
              : const AppLoadingListView(height: 160, itemCount: 3);
        }

        return RefreshIndicator(
          onRefresh: () => _refresh(bloc),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: context.isTablet ? 600 : double.infinity,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 14.h,
                  children: [
                    ProductDetailsImage(product: product),
                    ProductInfoSection(product: product),
                    ProductStockCard(
                      product: product,
                      stock: bloc.stock,
                      loading: bloc.stockLoading,
                      failed: bloc.stockFailed,
                      onRetry: () =>
                          bloc.add(const LoadProductDetailsEvent(reset: false)),
                    ),
                    SizedBox(height: 12.h),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
