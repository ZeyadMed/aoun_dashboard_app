import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/product_form_bloc.dart';

/// الحفظ نجح → رسالة والشاشة بتقفل (الليستة والتفاصيل بيتحدّثوا لوحدهم).
/// الفشل بيظهر تحت الفورم (`SheetErrorText`) مش هنا.
class ProductFormListener extends StatelessWidget {
  const ProductFormListener({
    super.key,
    required this.isEdit,
    required this.child,
  });

  final bool isEdit;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProductFormBloc, ProductFormState>(
      listenWhen: (p, c) => p.status != c.status && c.status == Status.success,
      listener: (context, state) {
        AppSnack.success(
          context,
          (isEdit ? 'products.updated' : 'products.created').tr(),
        );
        if (context.canPop()) context.pop(state.data);
      },
      child: child,
    );
  }
}
