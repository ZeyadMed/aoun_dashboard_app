import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../shared/logic/purchase_invoice_actions_bloc.dart';
import '../logic/purchase_invoice_details_bloc.dart';

/// - التأكيد نجح → رسالة (التفاصيل بتتحدّث لوحدها).
/// - الحذف نجح → رسالة السيرفر ورجوع.
/// - أي أكشن فشل → رسالة السيرفر ("لا يمكن حذف هذه الفاتورة: ..." مثلاً).
/// - التحديث فشل والتفاصيل القديمة ظاهرة → SnackBar.
class PurchaseInvoiceDetailsListener extends StatelessWidget {
  const PurchaseInvoiceDetailsListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<PurchaseInvoiceActionsBloc, PurchaseInvoiceActionsState>(
          listenWhen: (p, c) => p.status != c.status,
          listener: (context, state) {
            switch (state.status) {
              case Status.success
                  when state.data == PurchaseInvoiceAction.delete:
                final message = state.metadata['result'] as String?;
                AppSnack.success(
                  context,
                  message ?? 'purchase_invoices.deleted'.tr(),
                );
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRouter.purchaseInvoices);
                }
              case Status.success:
                AppSnack.success(context, 'purchase_invoices.confirmed'.tr());
              case Status.failure:
                AppSnack.error(context, state.errorMessage ?? 'common.error'.tr());
              default:
                break;
            }
          },
        ),
        BlocListener<PurchaseInvoiceDetailsBloc, PurchaseInvoiceDetailsState>(
          listenWhen: (p, c) =>
              p.status != c.status &&
              c.status == Status.failure &&
              c.data != null,
          listener: (context, state) =>
              AppSnack.error(context, state.errorMessage ?? 'common.error'.tr()),
        ),
      ],
      child: child,
    );
  }
}
