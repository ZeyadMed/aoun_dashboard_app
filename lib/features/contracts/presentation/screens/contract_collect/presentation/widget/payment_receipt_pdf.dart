import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../../../../core/helpers/helpers.dart';
import '../../data/contract_collect_model_request.dart';

/// إيصال استلام الدفعة كملف PDF للطباعة أو المشاركة.
///
/// مفيهوش بيانات داخلية غير اسم الخزنة (زي ما بيظهر في الإيصال الورقي)،
/// فممكن يتبعت للعميل.
abstract final class PaymentReceiptPdf {
  const PaymentReceiptPdf._();

  static Future<Uint8List> build(PaymentReceipt receipt) async {
    final title = 'installments.receipt.title'.tr();
    final doc = pw.Document(title: title, creator: 'app.name'.tr());
    final pageTheme = await AppPdf.pageTheme();
    final draft = receipt.draft;
    final method = draft.request.paymentMethod;
    final notes = draft.request.notes;

    doc.addPage(
      pw.MultiPage(
        pageTheme: pageTheme,
        footer: AppPdf.pageFooter,
        build: (context) => [
          _header(title, receipt),
          AppPdf.fieldsGrid([
            ('installments.receipt.client'.tr(), draft.client.fullName),
            (
              'installments.receipt.contract'.tr(),
              'contracts.contract_no'
                  .tr(namedArgs: {'id': '${receipt.contractId}'}),
            ),
            ('installments.receipt.voucher'.tr(), receipt.voucherNumber),
            ('installments.receipt.date'.tr(), AppFormat.dateTime(receipt.date)),
            (
              'installments.receipt.treasury'.tr(),
              draft.treasuryName ?? '-',
            ),
            if (method != null) ('installments.receipt.method'.tr(), method),
            (
              'installments.receipt.remaining'.tr(),
              AppFormat.money(draft.remainingAfter),
            ),
            if (notes != null) ('installments.receipt.notes'.tr(), notes),
          ]),
          if (receipt.allocations.isNotEmpty) ...[
            AppPdf.sectionTitle('installments.receipt.covered'.tr()),
            AppPdf.table(
              columns: [
                AppPdfColumn('installments.receipt.col_installment'.tr()),
                AppPdfColumn(
                  'installments.receipt.col_amount'.tr(),
                  flex: 2,
                ),
              ],
              rows: [
                for (final allocation in receipt.allocations)
                  [
                    AppPdf.cell('${allocation.sequence}'),
                    AppPdf.cell(AppFormat.money(allocation.amount)),
                  ],
              ],
            ),
          ],
        ],
      ),
    );
    return doc.save();
  }

  /// اسم التطبيق والعنوان، والمبلغ المستلم بخط كبير.
  static pw.Widget _header(String title, PaymentReceipt receipt) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 14),
      padding: const pw.EdgeInsets.only(bottom: 10),
      decoration: pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(color: AppPdfStyle.primary, width: 1.5),
        ),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'app.name'.tr(),
                  style: AppPdfStyle.section.copyWith(
                    color: AppPdfStyle.primary,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(title, style: AppPdfStyle.title),
              ],
            ),
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(
                'installments.receipt.amount'.tr(),
                style: AppPdfStyle.label,
              ),
              pw.SizedBox(height: 2),
              pw.Text(
                AppFormat.money(receipt.amount),
                style: AppPdfStyle.title.copyWith(color: AppPdfStyle.primary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
