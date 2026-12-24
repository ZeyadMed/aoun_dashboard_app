import 'package:easy_localization/easy_localization.dart';

import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../models/contract_details_model.dart';

/// كشف حساب العقد كنص للمشاركة على واتساب أو النسخ.
///
/// مفيهوش أي بيانات داخلية (التكلفة، العمولة) — ممكن يتبعت للعميل.
abstract final class ContractStatementText {
  const ContractStatementText._();

  static String build(ContractDetails details) {
    final contract = details.contract;
    final summary = details.summary;
    final next = details.nextInstallment;

    String line(String key, [Map<String, String>? args]) =>
        'contracts.statement.$key'.tr(namedArgs: args);

    return [
      line('title', {'id': '${details.id}'}),
      line('client', {'name': details.client.fullName}),
      line('date', {'date': AppFormat.date(contract.dateOfSale)}),
      if (details.productNames != null)
        line('items', {'items': details.productNames!}),
      line('payment_type', {'type': contract.paymentType.label}),
      line('status', {'status': contract.status.label}),
      '',
      line('total', {'amount': AppFormat.money(summary.totalContractAmount)}),
      line('paid', {'amount': AppFormat.money(summary.totalPaid)}),
      line('remaining', {'amount': AppFormat.money(summary.totalRemaining)}),
      if (summary.overdueAmount > 0)
        line('overdue', {'amount': AppFormat.money(summary.overdueAmount)}),
      if (next != null && contract.status == ContractStatus.active)
        line('next', {
          'n': '${next.sequence}',
          'amount': AppFormat.money(next.amount),
          'date': AppFormat.date(next.dueDate),
        }),
      if (details.installments.isNotEmpty) ...[
        '',
        line('installments_title', {
          'paid': '${summary.paidInstallmentsCount}',
          'total': '${summary.totalInstallmentsCount}',
        }),
        for (final installment in details.installments)
          line('installment', {
            'n': '${installment.sequence}',
            'date': AppFormat.date(installment.dueDate),
            'amount': AppFormat.money(installment.dueAmount),
            'status': installment.status.label,
          }),
      ],
    ].join('\n');
  }
}
