import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../models/statement_models.dart';
import 'company_entry_title.dart';

/// كشف حساب الشركة كملف PDF (A4): الإجماليات، والفترة والنوع، والحركات.
abstract final class CompanyStatementPdf {
  const CompanyStatementPdf._();

  static Future<Uint8List> build(
    CompanyStatement statement,
    CompanyStatementFilter filter,
  ) async {
    final title = 'shareholders.company_statement_title'.tr();
    final doc = pw.Document(title: title, creator: 'app.name'.tr());
    final pageTheme = await AppPdf.pageTheme();
    final period = filter.period;
    final entries = statement.entries.data;
    final kind = filter.kind;

    doc.addPage(
      pw.MultiPage(
        pageTheme: pageTheme,
        maxPages: AppPdf.maxPages,
        footer: AppPdf.pageFooter,
        build: (context) => [
          AppPdf.header(title),
          AppPdf.sectionTitle('shareholders.pdf_totals'.tr()),
          AppPdf.fieldsGrid([
            (
              'shareholders.company_balance'.tr(),
              AppFormat.money(statement.currentBalance),
            ),
            (
              'shareholders.net_balance'.tr(),
              AppFormat.money(statement.netBalance),
            ),
            (
              'shareholders.total_received'.tr(),
              AppFormat.money(statement.totalReceived),
            ),
            (
              'shareholders.total_paid'.tr(),
              AppFormat.money(statement.totalPaid),
            ),
            (
              'shareholders.period'.tr(),
              period.isSet
                  ? '${AppFormat.date(period.from)} - ${AppFormat.date(period.to)}'
                  : 'shareholders.all_periods'.tr(),
            ),
            (
              'shareholders.entry_type_label'.tr(),
              kind?.label ?? 'common.all'.tr(),
            ),
            if (kind != null)
              (
                'shareholders.company_kind_sum'.tr(
                  namedArgs: {'kind': kind.label},
                ),
                AppFormat.money(statement.totalOf(kind)),
              ),
          ]),
          AppPdf.sectionTitle('shareholders.pdf_entries'.tr()),
          if (entries.isEmpty)
            pw.Text(
              'shareholders.no_entries_title'.tr(),
              style: AppPdfStyle.caption,
            )
          else
            AppPdf.table(
              columns: [
                AppPdfColumn('shareholders.date'.tr(), flex: 1.8),
                AppPdfColumn('shareholders.company_kind_label'.tr(), flex: 1.3),
                AppPdfColumn('shareholders.company_details'.tr(), flex: 3.2),
                AppPdfColumn('shareholders.amount'.tr(), flex: 2),
                AppPdfColumn('shareholders.company_balance_after'.tr(), flex: 2),
                AppPdfColumn('shareholders.notes'.tr(), flex: 3),
              ],
              rows: [
                for (final e in entries)
                  [
                    AppPdf.cell(AppFormat.date(e.date)),
                    AppPdf.cell(e.kind.label),
                    AppPdf.cell(
                      [
                        companyEntryTitle(e),
                        if (e.counterpartyTreasuryName.isNotEmpty &&
                            !e.referenceType.isTransfer)
                          e.counterpartyTreasuryName,
                        if (e.voucherNumber.isNotEmpty)
                          'shareholders.voucher_no'.tr(
                            namedArgs: {'number': e.voucherNumber},
                          ),
                        ?e.classificationName,
                      ].join(' · '),
                    ),
                    AppPdf.cell(
                      AppFormat.number(e.signedAmount),
                      bold: true,
                      color: AppPdf.color(
                        e.isIncoming ? AppColors.success : AppColors.error,
                      ),
                    ),
                    AppPdf.cell(AppFormat.number(e.balanceAfter)),
                    AppPdf.cell(AppPdf.notes(e.notes)),
                  ],
              ],
            ),
        ],
      ),
    );
    return doc.save();
  }
}
