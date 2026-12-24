import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/product_model.dart';
import '../../../../shared/logic/product_actions_bloc.dart';
import '../logic/product_details_bloc.dart';
import '../widget/product_details_actions.dart';
import '../widget/product_details_body.dart';
import '../widget/product_details_listener.dart';

/// تفاصيل منتج: الصورة، والأسعار والتصنيف والحالة والوصف، والرصيد (من
/// `inventory/alerts`).
///
/// [initial] من كارت المنتج بيخلي التفاصيل تظهر على طول.
class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({
    super.key,
    required this.productId,
    this.initial,
  });

  final int productId;
  final Product? initial;

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewProducts) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'products.details_title'),
        body: NoPermissionView(),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<ProductDetailsBloc>(
          // الرصيد مش في `initial`، فالطلب بيتعمل دايماً.
          create: (_) =>
              getIt<ProductDetailsBloc>(param1: productId, param2: initial)
                ..add(const LoadProductDetailsEvent()),
        ),
        BlocProvider<ProductActionsBloc>(
          create: (_) => getIt<ProductActionsBloc>(),
        ),
      ],
      child: const ProductDetailsListener(
        child: Scaffold(
          appBar: CustomAppBar(
            title: 'products.details_title',
            actions: [ProductDetailsActions()],
          ),
          body: ProductDetailsBody(),
        ),
      ),
    );
  }
}
