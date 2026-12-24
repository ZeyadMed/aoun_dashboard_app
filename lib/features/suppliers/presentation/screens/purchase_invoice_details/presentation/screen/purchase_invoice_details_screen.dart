import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/purchase_invoice_model.dart';
import '../../../../shared/logic/purchase_invoice_actions_bloc.dart';
import '../logic/purchase_invoice_details_bloc.dart';
import '../widget/purchase_invoice_details_body.dart';
import '../widget/purchase_invoice_details_listener.dart';

/// تفاصيل فاتورة شراء — محتاجة `PurchaseInvoices.View`. المندوب بيشوف
/// فواتيره هو بس (غيرها بيرجع 404).
class PurchaseInvoiceDetailsScreen extends StatelessWidget {
  const PurchaseInvoiceDetailsScreen({
    super.key,
    required this.invoiceId,
    this.initial,
  });

  final int invoiceId;

  /// لو جاية من شاشة تانية (بعد الحفظ مثلاً) بتظهر على طول.
  final PurchaseInvoiceDetails? initial;

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewPurchaseInvoices) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'purchase_invoices.details_title'),
        body: NoPermissionView(),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<PurchaseInvoiceDetailsBloc>(
          create: (_) {
            final bloc = getIt<PurchaseInvoiceDetailsBloc>(
              param1: invoiceId,
              param2: initial,
            );
            // حتى لو [initial] موجودة، بتتحمّل تاني بهدوء عشان تبقى أحدث.
            return bloc
              ..add(LoadPurchaseInvoiceDetailsEvent(silent: initial != null));
          },
        ),
        BlocProvider<PurchaseInvoiceActionsBloc>(
          create: (_) => getIt<PurchaseInvoiceActionsBloc>(),
        ),
      ],
      child: const PurchaseInvoiceDetailsListener(
        child: PurchaseInvoiceDetailsBody(),
      ),
    );
  }
}
