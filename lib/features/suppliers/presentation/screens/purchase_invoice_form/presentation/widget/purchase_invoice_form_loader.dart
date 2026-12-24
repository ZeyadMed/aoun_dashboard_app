import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/purchase_invoice_model.dart';
import '../../../purchase_invoice_details/presentation/logic/purchase_invoice_details_bloc.dart';

/// بيجيب تفاصيل الفاتورة قبل فورم التعديل لو متبعتتش في `extra` (لينك
/// مباشر مثلاً) — التعديل لازم يبعت كل الحقول، فالفورم مينفعش يتفتح فاضي.
class PurchaseInvoiceFormLoader extends StatelessWidget {
  const PurchaseInvoiceFormLoader({
    super.key,
    required this.invoiceId,
    required this.builder,
    this.initial,
  });

  final int invoiceId;
  final PurchaseInvoiceDetails? initial;
  final Widget Function(PurchaseInvoiceDetails details) builder;

  @override
  Widget build(BuildContext context) {
    final initial = this.initial;
    if (initial != null) return builder(initial);

    return BlocProvider<PurchaseInvoiceDetailsBloc>(
      create: (_) => getIt<PurchaseInvoiceDetailsBloc>(param1: invoiceId)
        ..add(const LoadPurchaseInvoiceDetailsEvent()),
      child: BlocBuilder<PurchaseInvoiceDetailsBloc, PurchaseInvoiceDetailsState>(
        // بعد ما الفورم يتفتح، تحديث التفاصيل ميبنيهوش من جديد.
        buildWhen: (previous, _) => previous.data == null,
        builder: (context, state) {
          final details = state.data;
          if (details != null) return builder(details);

          return Center(
            child: state.status == Status.failure
                ? AppErrorView(
                    message: state.errorMessage ?? 'common.error'.tr(),
                    onRetry: () => context
                        .read<PurchaseInvoiceDetailsBloc>()
                        .add(const LoadPurchaseInvoiceDetailsEvent()),
                  )
                : const CircularProgressIndicator.adaptive(),
          );
        },
      ),
    );
  }
}
