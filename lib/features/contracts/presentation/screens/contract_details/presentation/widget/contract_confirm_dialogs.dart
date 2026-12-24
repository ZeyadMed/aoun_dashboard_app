import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/contract_details_model.dart';

/// تأكيد إلغاء العقد — الرسالة بتقول إيه اللي هيحصل بالظبط: البضاعة
/// بترجع للمخزن (لو العقد من المخزن) والمقدم بيترد (لو فيه مقدم).
abstract final class CancelContractDialog {
  const CancelContractDialog._();

  static Future<bool> show(
    BuildContext context, {
    required ContractDetails details,
  }) {
    final contract = details.contract;
    final fromWarehouse = !contract.isDirectContract;
    final refund = contract.downPayment > 0;
    final amount = AppFormat.money(contract.downPayment);

    final body = switch ((fromWarehouse, refund)) {
      (true, true) => 'contracts.cancel_body_goods_refund'
          .tr(namedArgs: {'amount': amount}),
      (true, false) => 'contracts.cancel_body_goods'.tr(),
      (false, true) =>
        'contracts.cancel_body_refund'.tr(namedArgs: {'amount': amount}),
      (false, false) => 'contracts.cancel_body'.tr(),
    };

    return AppConfirmDialog.show(
      context,
      title: 'contracts.cancel_title'.tr(),
      message: body,
      confirmLabel: 'contracts.cancel_contract'.tr(),
      color: AppColors.warning,
    );
  }
}

/// تأكيد حذف دفعة تحصيل: الفلوس بتتخصم من الخزنة وباقي الدفعات بيتوزع
/// من جديد.
abstract final class DeletePaymentDialog {
  const DeletePaymentDialog._();

  static Future<bool> show(
    BuildContext context, {
    required ContractPayment payment,
  }) {
    return AppConfirmDialog.show(
      context,
      title: 'installments.delete_payment.title'.tr(),
      message: 'installments.delete_payment.body'.tr(
        namedArgs: {
          'amount': AppFormat.money(payment.amount),
          'treasury':
              payment.treasuryName ?? 'installments.default_treasury'.tr(),
        },
      ),
      confirmLabel: 'common.delete'.tr(),
      color: AppColors.error,
    );
  }
}

/// تأكيد إلغاء كل الدفعات اللي لمست القسط.
///
/// بيعرض السندات اللي هتتلغي بقيمتها **الكاملة** (`voucherTotal`)، وبينبّه
/// لو سند منهم أكبر من الجزء اللي راح للقسط ده — يعني مغطّي أقساط تانية
/// وهيتلغي كله. وبيشجّع على "حذف دفعة" من تبويب الدفعات لأنه أدق.
abstract final class CancelInstallmentPaymentsDialog {
  const CancelInstallmentPaymentsDialog._();

  static Future<bool> show(
    BuildContext context, {
    required ContractInstallment installment,
  }) {
    // نفس السند ممكن يظهر مرتين لو اتقسم على نفس القسط.
    final vouchers = <int, InstallmentPart>{
      for (final part in installment.parts) part.voucherId: part,
    }.values.toList();
    final coversOthers = installment.parts.any(
      (part) => part.voucherTotal > part.amount,
    );

    return AppConfirmDialog.show(
      context,
      title: 'installments.cancel_installment.title'
          .tr(namedArgs: {'n': '${installment.sequence}'}),
      message: [
        'installments.cancel_installment.body'.tr(),
        for (final part in vouchers)
          'installments.cancel_installment.line'.tr(
            namedArgs: {
              'voucher': part.voucherNumber.isEmpty
                  ? '#${part.voucherId}'
                  : part.voucherNumber,
              'amount': AppFormat.money(part.voucherTotal),
            },
          ),
        if (coversOthers) ...[
          '',
          'installments.cancel_installment.wider_note'.tr(),
        ],
        '',
        'installments.cancel_installment.tip'.tr(),
      ].join('\n'),
      confirmLabel: 'installments.cancel_installment.confirm'.tr(),
      color: AppColors.error,
    );
  }
}

/// تأكيد الحذف النهائي للعقد الملغي.
abstract final class DeleteContractDialog {
  const DeleteContractDialog._();

  static Future<bool> show(
    BuildContext context, {
    required ContractDetails details,
  }) {
    final hasInvoice = details.supplierInvoice != null;

    return AppConfirmDialog.show(
      context,
      title: 'contracts.delete_title'.tr(),
      message: [
        'contracts.delete_body'.tr(),
        if (hasInvoice) 'contracts.delete_body_invoice'.tr(),
      ].join('\n'),
      confirmLabel: 'common.delete'.tr(),
      color: AppColors.error,
    );
  }
}
