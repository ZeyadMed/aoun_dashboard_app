import 'dart:typed_data';
import 'dart:ui' show Color;

import 'package:easy_localization/easy_localization.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/contract_details_model.dart';
import '../../../../shared/contract_badges.dart';

/// كشف حساب العقد كملف PDF (A4) للمشاركة.
///
/// زي [ContractStatementText]: مفيهوش أي بيانات داخلية (التكلفة، العمولة،
/// المندوب، المورد، الخزنة)، فممكن يتبعت للعميل.
abstract final class ContractStatementPdf {
  const ContractStatementPdf._();

  static Future<Uint8List> build(ContractDetails details) async {
    final title = 'contracts.statement.title'.tr(
      namedArgs: {'id': '${details.id}'},
    );
    final doc = pw.Document(title: title, creator: 'app.name'.tr());
    final pageTheme = await AppPdf.pageTheme();
    final issuedOn = DateTime.now();

    doc.addPage(
      pw.MultiPage(
        pageTheme: pageTheme,
        // الافتراضي 20 صفحة (حوالي 400 قسط ودفعة)، وبعدها بيرمي exception.
        maxPages: 100,
        header: (context) => context.pageNumber == 1
            ? _header(title, issuedOn, details.contract.status)
            : _runningHeader(title, details.client.fullName),
        footer: AppPdf.pageFooter,
        build: (context) => [
          AppPdf.sectionTitle('contracts.tab_info'.tr()),
          AppPdf.fieldsGrid(_infoFields(details)),
          pw.SizedBox(height: 6),
          _summary(details.summary),
          ?_nextInstallment(details),
          if (details.items.isNotEmpty) ..._items(details.items),
          ..._installments(details),
          if (details.payments.isNotEmpty) ..._payments(details.payments),
        ],
      ),
    );
    return doc.save();
  }

  static pw.Widget _header(
    String title,
    DateTime issuedOn,
    ContractStatus status,
  ) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 6),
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
              if (status != ContractStatus.unknown) _statusChip(status),
              pw.SizedBox(height: 6),
              pw.Text(
                'contracts.pdf.issued_on'.tr(
                  namedArgs: {'date': AppFormat.date(issuedOn)},
                ),
                style: AppPdfStyle.caption,
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// رأس الصفحات بعد الأولى: العنوان واسم العميل بس.
  static pw.Widget _runningHeader(String title, String client) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 10),
      padding: const pw.EdgeInsets.only(bottom: 6),
      decoration: pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(color: AppPdfStyle.border, width: 0.5),
        ),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(title, style: AppPdfStyle.caption),
          pw.Text(client, style: AppPdfStyle.caption),
        ],
      ),
    );
  }

  static pw.Widget _statusChip(ContractStatus status) {
    final (color, background) = ContractStatusChip.colorsOf(status);
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: pw.BoxDecoration(
        color: AppPdf.color(background),
        borderRadius: pw.BorderRadius.circular(10),
      ),
      child: pw.Text(
        status.label,
        style: AppPdfStyle.cellBold.copyWith(color: AppPdf.color(color)),
      ),
    );
  }

  /// بالترتيب ده عشان كل سطر فيه حقلين من نفس النوع، والعنوان (أطول حقل)
  /// في الآخر لوحده.
  static List<(String, String)> _infoFields(ContractDetails details) {
    final contract = details.contract;
    final client = details.client;
    final address = client.address?.trim() ?? '';
    final phone = client.phoneNumber.isEmpty ? '-' : client.phoneNumber;

    return [
      ('contracts.client'.tr(), client.fullName),
      ('contracts.phone'.tr(), phone),
      ('contracts.sale_date'.tr(), AppFormat.date(contract.dateOfSale)),
      ('contracts.payment_type'.tr(), contract.paymentType.label),
      ('contracts.cash_price'.tr(), AppFormat.money(contract.cashPrice)),
      ('contracts.down_payment'.tr(), AppFormat.money(contract.downPayment)),
      if (!contract.paymentType.isCash) ...[
        (
          'contracts.installments_count'.tr(),
          AppFormat.integer(contract.installmentsCount),
        ),
        (
          'contracts.installment_amount'.tr(),
          AppFormat.money(contract.installmentAmount),
        ),
        (
          'contracts.payment_frequency'.tr(),
          contract.paymentFrequency.label,
        ),
        (
          'contracts.first_installment'.tr(),
          AppFormat.date(contract.firstInstallmentDate),
        ),
      ],
      if (address.isNotEmpty) ('clients.address'.tr(), address),
    ];
  }

  /// الإجمالي والمدفوع والمتبقي، والمتأخر لو فيه.
  static pw.Widget _summary(ContractDetailsSummary summary) {
    pw.Widget box(String label, num amount, Color color, Color background) {
      return pw.Expanded(
        child: pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: pw.BoxDecoration(
            color: AppPdf.color(background),
            borderRadius: pw.BorderRadius.circular(6),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(label, style: AppPdfStyle.label),
              pw.SizedBox(height: 3),
              pw.Text(
                AppFormat.money(amount),
                style: AppPdfStyle.section.copyWith(
                  color: AppPdf.color(color),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final boxes = [
      box(
        'contracts.total'.tr(),
        summary.totalContractAmount,
        AppColors.textPrimary,
        AppColors.bgTertiary,
      ),
      box(
        'contracts.paid'.tr(),
        summary.totalPaid,
        AppColors.success,
        AppColors.successLight,
      ),
      box(
        'contracts.remaining'.tr(),
        summary.totalRemaining,
        AppColors.mainAppColor,
        AppColors.mainLight,
      ),
      if (summary.overdueAmount > 0)
        box(
          'contracts.overdue'.tr(),
          summary.overdueAmount,
          AppColors.error,
          AppColors.errorLight,
        ),
    ];

    return pw.Row(
      children: [
        for (var i = 0; i < boxes.length; i++) ...[
          if (i > 0) pw.SizedBox(width: 8),
          boxes[i],
        ],
      ],
    );
  }

  static pw.Widget? _nextInstallment(ContractDetails details) {
    final next = details.nextInstallment;
    if (next == null || details.contract.status != ContractStatus.active) {
      return null;
    }

    return pw.Container(
      width: double.infinity,
      margin: const pw.EdgeInsets.only(top: 8),
      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: pw.BoxDecoration(
        color: AppPdf.color(AppColors.infoLight),
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Text(
        'contracts.statement.next'.tr(
          namedArgs: {
            'n': '${next.sequence}',
            'amount': AppFormat.money(next.amount),
            'date': AppFormat.date(next.dueDate),
          },
        ),
        style: AppPdfStyle.value.copyWith(color: AppPdf.color(AppColors.info)),
      ),
    );
  }

  static List<pw.Widget> _items(List<ContractLineItem> items) => [
        AppPdf.sectionTitle('contracts.items'.tr()),
        AppPdf.table(
          columns: [
            const AppPdfColumn('#', flex: 0.5),
            AppPdfColumn(
              'contracts.pdf.col_item'.tr(),
              flex: 5,
              alignment: pw.AlignmentDirectional.centerStart,
            ),
            AppPdfColumn('contracts.quantity'.tr(), flex: 1.2),
          ],
          rows: [
            for (final (index, item) in items.indexed)
              [
                AppPdf.cell('${index + 1}'),
                AppPdf.cell(item.productName),
                AppPdf.cell(AppFormat.number(item.quantity)),
              ],
          ],
        ),
      ];

  static List<pw.Widget> _installments(ContractDetails details) {
    final summary = details.summary;
    final installments = details.installments;

    if (installments.isEmpty) {
      if (!details.contract.paymentType.isCash) return const [];
      return [
        pw.SizedBox(height: 12),
        pw.Text(
          'contracts.no_installments_cash'.tr(),
          style: AppPdfStyle.caption,
        ),
      ];
    }

    return [
      AppPdf.sectionTitle(
        'contracts.pdf.installments_title'.tr(
          namedArgs: {
            'paid': '${summary.paidInstallmentsCount}',
            'total': '${summary.totalInstallmentsCount}',
          },
        ),
      ),
      AppPdf.table(
        columns: [
          const AppPdfColumn('#', flex: 0.5),
          AppPdfColumn('contracts.pdf.col_due_date'.tr(), flex: 1.3),
          AppPdfColumn('contracts.pdf.col_amount'.tr(), flex: 1.4),
          AppPdfColumn('contracts.paid'.tr(), flex: 1.4),
          AppPdfColumn('contracts.remaining'.tr(), flex: 1.4),
          AppPdfColumn('contracts.status'.tr(), flex: 1.1),
        ],
        rows: [
          for (final installment in installments)
            [
              AppPdf.cell('${installment.sequence}'),
              AppPdf.cell(AppFormat.date(installment.dueDate)),
              AppPdf.cell(AppFormat.money(installment.dueAmount)),
              AppPdf.cell(AppFormat.money(installment.paidAmount)),
              AppPdf.cell(AppFormat.money(installment.remaining)),
              AppPdf.cell(
                installment.status.label,
                color: AppPdf.color(
                  InstallmentStatusChip.colorsOf(installment.status).$1,
                ),
                bold: true,
              ),
            ],
        ],
      ),
    ];
  }

  static List<pw.Widget> _payments(List<ContractPayment> payments) => [
        AppPdf.sectionTitle('contracts.tab_payments'.tr()),
        AppPdf.table(
          columns: [
            AppPdfColumn('contracts.pdf.col_voucher'.tr(), flex: 1.2),
            AppPdfColumn('contracts.pdf.col_date'.tr(), flex: 1.2),
            AppPdfColumn('contracts.pdf.col_kind'.tr(), flex: 1.2),
            AppPdfColumn('contracts.pdf.col_amount'.tr(), flex: 1.4),
          ],
          rows: [
            for (final payment in payments)
              [
                AppPdf.cell(
                  payment.voucherNumber.isEmpty
                      ? '#${payment.id}'
                      : payment.voucherNumber,
                ),
                AppPdf.cell(AppFormat.date(payment.date)),
                AppPdf.cell(payment.kind.label),
                AppPdf.cell(AppFormat.money(payment.amount)),
              ],
          ],
        ),
      ];
}
