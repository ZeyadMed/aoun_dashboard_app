import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/enum/status.dart';
import '../../../../core/helpers/helpers.dart';
import '../../../../core/service_locator/init/init.dart';
import '../../../contracts/models/lookup_models.dart';
import '../../../contracts/presentation/shared/logic/contract_lookups_bloc.dart';
import '../../models/supplier_statement_model.dart';
import 'logic/supplier_payment_bloc.dart';
import 'payment_form_view.dart';
import 'supplier_payment_receipt.dart';

/// BottomSheet "دفع للمورد" — دفعة مباشرة جديدة، أو تعديل دفعة ([payment]).
///
/// المبلغ بيتوزّع على الفواتير الأقدم أولاً. بعد النجاح الشيت بتعرض إيصال
/// بسيط ("المستحق قبل ← بعد")، وكشف الحساب بيتحدّث لوحده.
abstract final class SupplierPaymentSheet {
  const SupplierPaymentSheet._();

  /// [outstanding] = المستحق الحالي على المورد.
  static Future<void> show(
    BuildContext context, {
    required int supplierId,
    required String supplierName,
    required num outstanding,
    StatementPayment? payment,
  }) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => MultiBlocProvider(
      providers: [
        BlocProvider<SupplierPaymentBloc>(
          create: (_) => getIt<SupplierPaymentBloc>(),
        ),
        BlocProvider<ContractLookupsBloc>(
          create: (_) => getIt<ContractLookupsBloc>()
            ..add(const LoadContractLookupsEvent({LookupType.treasuries})),
        ),
      ],
      child: _SupplierPaymentContent(
        supplierId: supplierId,
        supplierName: supplierName,
        outstanding: outstanding,
        payment: payment,
      ),
    ),
  );
}

class _SupplierPaymentContent extends StatelessWidget {
  const _SupplierPaymentContent({
    required this.supplierId,
    required this.supplierName,
    required this.outstanding,
    this.payment,
  });

  final int supplierId;
  final String supplierName;
  final num outstanding;
  final StatementPayment? payment;

  @override
  Widget build(BuildContext context) {
    final payment = this.payment;
    // في التعديل السيرفر بيحسب المستحق من غير الدفعة نفسها.
    final max = outstanding + (payment?.amount ?? 0);

    return BlocBuilder<SupplierPaymentBloc, SupplierPaymentState>(
      buildWhen: (p, c) => p.status != c.status,
      builder: (context, state) {
        final receipt = state.data;
        if (state.status == Status.success && receipt != null) {
          return SupplierPaymentReceipt(receipt: receipt, edited: payment != null);
        }

        return PaymentFormView<SupplierPaymentBloc, SupplierPaymentState>(
          title: (payment == null ? 'suppliers.pay' : 'suppliers.edit_payment')
              .tr(),
          subtitle: supplierName,
          max: max,
          initial: payment == null
              ? null
              : PaymentFormInitial(
                  amount: payment.amount,
                  treasuryId: payment.treasuryId,
                  date: payment.date,
                  // ⚠️ `null` بيمسح الملاحظة — فالحالية بتتبعت زي ما هي.
                  notes: payment.notes,
                ),
          quickAmounts: [
            ('suppliers.all_outstanding'.tr(), max),
            ('suppliers.half'.tr(), AppFormat.round2(max / 2)),
            (AppFormat.number(1000), 1000),
            (AppFormat.number(5000), 5000),
          ],
          previewBuilder: (amount) => 'suppliers.payment_preview'.tr(
            namedArgs: {'amount': AppFormat.money(max - amount)},
          ),
          confirmTitle: 'suppliers.payment_confirm_title'.tr(),
          confirmMessage: (amount) => 'suppliers.payment_confirm_body'.tr(
            namedArgs: {
              'amount': AppFormat.money(amount),
              'name': supplierName,
            },
          ),
          onSubmit: (request) => context.read<SupplierPaymentBloc>().add(
            SaveSupplierPaymentEvent(
              supplierId,
              request,
              voucherId: payment?.id,
            ),
          ),
        );
      },
    );
  }
}
