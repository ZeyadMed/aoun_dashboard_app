import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/purchase_invoice_form_bloc.dart';

/// - الحفظ نجح → رسالة، وفي الإنشاء تفاصيل الفاتورة مكان الفورم، وفي
///   التعديل رجوع للتفاصيل (بتتحدّث لوحدها).
/// - الحفظ فشل → رسالة السيرفر ("المبلغ المدفوع لا يمكن أن يتجاوز..." مثلاً).
class PurchaseInvoiceFormListener extends StatelessWidget {
  const PurchaseInvoiceFormListener({
    super.key,
    required this.child,
    this.isEdit = false,
  });

  final Widget child;
  final bool isEdit;

  @override
  Widget build(BuildContext context) {
    return BlocListener<PurchaseInvoiceFormBloc, PurchaseInvoiceFormState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: (context, state) {
        final saved = state.data;
        switch (state.status) {
          case Status.success when saved != null:
            AppSnack.success(context, 'purchase_invoices.saved'.tr());
            if (isEdit && context.canPop()) {
              context.pop();
              return;
            }
            context.pushReplacement(
              AppRouter.purchaseInvoiceDetailsPath(saved.id),
              extra: saved,
            );
          case Status.failure:
            AppSnack.error(context, state.errorMessage ?? 'common.error'.tr());
          default:
            break;
        }
      },
      child: child,
    );
  }
}
