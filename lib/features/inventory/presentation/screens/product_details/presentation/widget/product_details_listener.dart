import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../shared/product_delete_flow.dart';
import '../logic/product_details_bloc.dart';

/// الحذف نجح → الشاشة بتقفل. الحذف رجع 409 → "إيقاف المنتج". التحديث
/// فشل والتفاصيل القديمة ظاهرة → SnackBar.
class ProductDetailsListener extends StatelessWidget {
  const ProductDetailsListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ProductActionsListener(
      onDeleted: () {
        if (context.canPop()) context.pop();
      },
      child: BlocListener<ProductDetailsBloc, ProductDetailsState>(
        listenWhen: (p, c) =>
            p.status != c.status &&
            c.status == Status.failure &&
            c.data != null,
        listener: (context, state) =>
            AppSnack.error(context, state.errorMessage ?? 'common.error'.tr()),
        child: child,
      ),
    );
  }
}
