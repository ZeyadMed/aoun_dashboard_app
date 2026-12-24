import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/product_model.dart';
import '../../../../shared/logic/categories_bloc.dart';
import '../logic/product_form_bloc.dart';
import '../widget/product_form_listener.dart';
import '../widget/product_form_loader.dart';
import '../widget/product_form_view.dart';

/// إضافة منتج ([productId] = `null`) أو تعديله — `Products.FullAccess`.
///
/// في التعديل [initial] (من التفاصيل) بيملى الفورم على طول، ومن غيره
/// المنتج بيتحمّل الأول.
class ProductFormScreen extends StatelessWidget {
  const ProductFormScreen({super.key, this.productId, this.initial});

  final int? productId;
  final Product? initial;

  bool get _isEdit => productId != null;

  String get _title => _isEdit ? 'products.edit' : 'products.add';

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canManageProducts) {
      return Scaffold(
        appBar: CustomAppBar(title: _title),
        body: const NoPermissionView(),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<ProductFormBloc>(create: (_) => getIt<ProductFormBloc>()),
        BlocProvider<CategoriesBloc>(
          create: (_) =>
              getIt<CategoriesBloc>()..add(const LoadCategoriesEvent()),
        ),
      ],
      child: ProductFormListener(
        isEdit: _isEdit,
        child: Scaffold(
          appBar: CustomAppBar(title: _title),
          body: _isEdit && initial == null
              ? ProductFormLoader(
                  productId: productId!,
                  builder: (product) => ProductFormView(initial: product),
                )
              : ProductFormView(initial: initial),
        ),
      ),
    );
  }
}
