import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../contracts/models/lookup_models.dart';
import '../../../../../../contracts/presentation/shared/logic/contract_lookups_bloc.dart';
import '../../../../../models/purchase_invoice_model.dart';
import '../../../../shared/logic/purchase_invoice_actions_bloc.dart';
import '../../../../shared/payment_form_view.dart';

/// BottomSheet "تسجيل دفعة" على الفاتورة دي بس.
///
/// الدفعة دي مبتتعدلش ولا بتتحذف، فالفورم بيوجّه لـ "دفع للمورد" لو
/// المستخدم محتاج يعدّلها بعدين. التفاصيل بتتحدّث لوحدها بعد النجاح.
abstract final class InvoicePaymentSheet {
  const InvoicePaymentSheet._();

  static Future<void> show(
    BuildContext context, {
    required PurchaseInvoiceDetails invoice,
  }) async {
    final paid = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => MultiBlocProvider(
        providers: [
          // bloc خاص بالشيت عشان خطأ قديم في الشاشة ميظهرش هنا.
          BlocProvider<PurchaseInvoiceActionsBloc>(
            create: (_) => getIt<PurchaseInvoiceActionsBloc>(),
          ),
          BlocProvider<ContractLookupsBloc>(
            create: (_) => getIt<ContractLookupsBloc>()
              ..add(const LoadContractLookupsEvent({LookupType.treasuries})),
          ),
        ],
        child: _InvoicePaymentContent(invoice: invoice),
      ),
    );

    if (paid == true && context.mounted) {
      AppSnack.success(context, 'purchase_invoices.payment_done'.tr());
    }
  }
}

class _InvoicePaymentContent extends StatelessWidget {
  const _InvoicePaymentContent({required this.invoice});

  final PurchaseInvoiceDetails invoice;

  @override
  Widget build(BuildContext context) {
    final remaining = invoice.remainingAmount;

    return BlocListener<PurchaseInvoiceActionsBloc, PurchaseInvoiceActionsState>(
      listenWhen: (p, c) => p.status != c.status && c.status == Status.success,
      listener: (context, _) => Navigator.of(context).pop(true),
      child: PaymentFormView<PurchaseInvoiceActionsBloc,
          PurchaseInvoiceActionsState>(
        title: 'purchase_invoices.payment_title'.tr(),
        subtitle: '${invoice.invoiceNumber} · ${invoice.supplierName}',
        max: remaining,
        quickAmounts: [
          ('purchase_invoices.all_remaining'.tr(), remaining),
          ('suppliers.half'.tr(), AppFormat.round2(remaining / 2)),
        ],
        previewBuilder: (amount) => 'purchase_invoices.remaining_after'.tr(
          namedArgs: {'amount': AppFormat.money(remaining - amount)},
        ),
        hint: 'purchase_invoices.payment_hint'.tr(),
        confirmTitle: 'purchase_invoices.payment_confirm_title'.tr(),
        confirmMessage: (amount) => 'purchase_invoices.payment_confirm_body'.tr(
          namedArgs: {'amount': AppFormat.money(amount)},
        ),
        onSubmit: (request) => context.read<PurchaseInvoiceActionsBloc>().add(
          PayPurchaseInvoiceEvent(invoice.id, request),
        ),
      ),
    );
  }
}
