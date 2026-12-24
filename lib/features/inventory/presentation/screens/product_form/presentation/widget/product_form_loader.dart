import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/product_model.dart';
import '../../../product_details/presentation/logic/product_details_bloc.dart';

/// التعديل من رابط مباشر (من غير `extra`): بيحمّل المنتج الأول، وبعدين
/// بيبني الفورم بيه مرة واحدة.
class ProductFormLoader extends StatelessWidget {
  const ProductFormLoader({
    super.key,
    required this.productId,
    required this.builder,
  });

  final int productId;
  final Widget Function(Product product) builder;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProductDetailsBloc>(
      create: (_) =>
          getIt<ProductDetailsBloc>(param1: productId)
            ..add(const LoadProductDetailsEvent()),
      child: BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
        // الفورم بيتبني مرة واحدة — تحديثات بعد كده متمسحش اللي المستخدم كتبه.
        buildWhen: (p, c) => p.data == null,
        builder: (context, state) {
          final product = state.data;
          if (product != null) return builder(product);
          if (state.status == Status.failure) {
            return AppErrorView(
              message: state.errorMessage ?? 'common.error'.tr(),
              onRetry: () => context.read<ProductDetailsBloc>().add(
                const LoadProductDetailsEvent(),
              ),
            );
          }
          return const AppLoadingListView(height: 80, itemCount: 5);
        },
      ),
    );
  }
}
