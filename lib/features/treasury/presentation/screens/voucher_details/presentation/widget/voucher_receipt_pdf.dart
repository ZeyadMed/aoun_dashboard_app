import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../models/voucher_model.dart';
import '../../../../shared/treasury_widgets.dart';
import '../../../../shared/vouchers/voucher_labels.dart';

/// إيصال السند كملف PDF (A4) للمشاركة: رأس بالنوع ورقم السند، والمبلغ
/// بخط كبير، والبيانات، وتوزيع الأقساط أو سطور السند المجمّع، والتوقيعات.
abstract final class VoucherReceiptPdf {
  const VoucherReceiptPdf._();

  static Future<Uint8List> build(Voucher voucher) async {
    final title = voucher.typeLabel;
    final doc = pw.Document(title: title, creator: 'app.name'.tr());
    final pageTheme = await AppPdf.pageTheme();

    doc.addPage(
      pw.MultiPage(
        pageTheme: pageTheme,
        footer: AppPdf.pageFooter,
        build: (context) => [
          _header(voucher, title),
          pw.SizedBox(height: 12),
          _amount(voucher),
          AppPdf.sectionTitle('vouchers.receipt_data'.tr()),
          AppPdf.fieldsGrid(_fields(voucher)),
          if (voucher.installmentAllocations.isNotEmpty) ...[
            AppPdf.sectionTitle('vouchers.allocations'.tr()),
            AppPdf.table(
              columns: [
                AppPdfColumn('vouchers.installment'.tr(), flex: 2),
                AppPdfColumn('treasury_common.amount'.tr(), flex: 2),
              ],
              rows: [
                for (final a in voucher.installmentAllocations)
                  [
                    AppPdf.cell(
                      'vouchers.installment_no'.tr(
                        namedArgs: {'number': '${a.sequence}'},
                      ),
                    ),
                    AppPdf.cell(AppFormat.money(a.amount), bold: true),
                  ],
              ],
            ),
          ],
          if (voucher.groupLines.isNotEmpty) ...[
            AppPdf.sectionTitle(
              'vouchers.group_lines'.tr(
                namedArgs: {'count': '${voucher.groupLines.length}'},
              ),
            ),
            AppPdf.table(
              columns: [
                AppPdfColumn('vouchers.party'.tr(), flex: 3),
                AppPdfColumn('treasury_common.treasury'.tr(), flex: 2),
                AppPdfColumn('treasury_common.amount'.tr(), flex: 2),
              ],
              rows: [
                for (final line in voucher.groupLines)
                  [
                    AppPdf.cell(line.name.isEmpty ? '-' : line.name),
                    AppPdf.cell(line.treasuryName ?? '-'),
                    AppPdf.cell(AppFormat.money(line.amount), bold: true),
                  ],
              ],
            ),
          ],
          pw.SizedBox(height: 40),
          _signatures(),
        ],
      ),
    );
    return doc.save();
  }

  static pw.Widget _header(Voucher voucher, String title) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 10),
      decoration: pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(color: AppPdfStyle.primary, width: 1.5),
        ),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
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
              pw.Text('vouchers.number'.tr(), style: AppPdfStyle.label),
              pw.SizedBox(height: 2),
              pw.Text(
                voucher.voucherNumber.isEmpty ? '-' : voucher.voucherNumber,
                textDirection: pw.TextDirection.ltr,
                style: AppPdfStyle.value,
              ),
              pw.SizedBox(height: 6),
              pw.Text(
                'vouchers.issued_on'.tr(
                  namedArgs: {'date': AppFormat.date(DateTime.now())},
                ),
                style: AppPdfStyle.caption,
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// المبلغ بخط كبير على خلفية بلون نوع السند.
  static pw.Widget _amount(Voucher voucher) {
    final (color, background) = voucherTypeColors(voucher.type);
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: pw.BoxDecoration(
        color: AppPdf.color(background),
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text('treasury_common.amount'.tr(), style: AppPdfStyle.section),
          pw.Text(
            AppFormat.money(voucher.amount),
            textDirection: pw.TextDirection.ltr,
            style: AppPdfStyle.title.copyWith(
              fontSize: 22,
              color: AppPdf.color(color),
            ),
          ),
        ],
      ),
    );
  }

  static List<(String, String)> _fields(Voucher voucher) {
    final notes = voucher.notes?.trim() ?? '';
    return [
      ('treasury_common.treasury'.tr(), _orDash(voucher.treasuryName)),
      ('vouchers.party'.tr(), voucher.partyLabel),
      ('vouchers.reference'.tr(), voucher.referenceLabel),
      ('treasury_common.date'.tr(), AppFormat.date(voucher.date)),
      if (notes.isNotEmpty) ('treasury_common.notes'.tr(), notes),
    ];
  }

  static pw.Widget _signatures() {
    pw.Widget line(String label) => pw.Expanded(
      child: pw.Column(
        children: [
          pw.Container(
            height: 0.8,
            color: AppPdfStyle.border,
            margin: const pw.EdgeInsets.symmetric(horizontal: 24),
          ),
          pw.SizedBox(height: 4),
          pw.Text(label, style: AppPdfStyle.caption),
        ],
      ),
    );

    return pw.Row(
      children: [
        line('vouchers.receiver_signature'.tr()),
        line('vouchers.accountant_signature'.tr()),
      ],
    );
  }

  static String _orDash(String value) => value.trim().isEmpty ? '-' : value;
}
