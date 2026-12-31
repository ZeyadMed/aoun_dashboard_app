import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../models/statement_models.dart';

/// كشف حساب المساهم كملف PDF (A4): بيانات المساهم والفترة، والإجماليات،
/// وجدول الحركات بملاحظاتها.
abstract final class ShareholderStatementPdf {
  const ShareholderStatementPdf._();

  static Future<Uint8List> build(
    ShareholderStatement statement,
    ShareholderStatementFilter filter,
  ) async {
    final title = 'shareholders.statement_pdf_title'.tr();
    final doc = pw.Document(title: title, creator: 'app.name'.tr());
    final pageTheme = await AppPdf.pageTheme();
    final s = statement.shareholder;
    final period = filter.period;
    final notes = s.notes?.trim() ?? '';

    doc.addPage(
      pw.MultiPage(
        pageTheme: pageTheme,
        maxPages: AppPdf.maxPages,
        footer: AppPdf.pageFooter,
        build: (context) => [
          AppPdf.header(title),
          AppPdf.sectionTitle('shareholders.pdf_shareholder'.tr()),
          AppPdf.fieldsGrid([
            ('shareholders.name'.tr(), s.name),
            ('shareholders.phone'.tr(), s.phoneNumber),
            ('shareholders.capital'.tr(), AppFormat.money(s.contributedAmount)),
            (
              'shareholders.company_percentage'.tr(),
              AppFormat.percent(s.companyPercentage),
            ),
            (
              'shareholders.period'.tr(),
              period.isSet
                  ? '${AppFormat.date(period.from)} - ${AppFormat.date(period.to)}'
                  : 'shareholders.all_periods'.tr(),
            ),
            if (filter.type != null)
              ('shareholders.entry_type_label'.tr(), filter.type!.label),
          ]),
          if (notes.isNotEmpty) ...[
            pw.Text('shareholders.notes'.tr(), style: AppPdfStyle.label),
            pw.SizedBox(height: 2),
            pw.Text(notes, style: AppPdfStyle.cell),
          ],
          AppPdf.sectionTitle('shareholders.pdf_totals'.tr()),
          AppPdf.fieldsGrid([
            (
              'shareholders.total_deposits'.tr(),
              AppFormat.money(statement.totalCapitalDeposited),
            ),
            (
              'shareholders.total_withdrawals'.tr(),
              AppFormat.money(statement.totalCapitalWithdrawn),
            ),
            (
              'shareholders.total_capitalized'.tr(),
              AppFormat.money(statement.totalProfitCapitalized),
            ),
            (
              'shareholders.total_distributed'.tr(),
              AppFormat.money(statement.totalProfitDistributed),
            ),
            (
              'shareholders.net_capital'.tr(),
              AppFormat.money(statement.netCapitalBalance),
            ),
            (
              'shareholders.accrued_profit'.tr(),
              AppFormat.money(statement.accruedProfit),
            ),
          ]),
          AppPdf.sectionTitle('shareholders.pdf_entries'.tr()),
          if (statement.entries.data.isEmpty)
            pw.Text(
              'shareholders.no_entries_title'.tr(),
              style: AppPdfStyle.caption,
            )
          else
            AppPdf.table(
              columns: [
                AppPdfColumn('shareholders.date'.tr(), flex: 2),
                AppPdfColumn('shareholders.voucher'.tr(), flex: 1.4),
                AppPdfColumn('shareholders.entry_type_label'.tr(), flex: 2.4),
                AppPdfColumn('shareholders.amount'.tr(), flex: 2.2),
                AppPdfColumn('shareholders.capital_after'.tr(), flex: 2.2),
                AppPdfColumn('shareholders.treasury'.tr(), flex: 2),
                AppPdfColumn('shareholders.notes'.tr(), flex: 3),
              ],
              rows: [
                for (final e in statement.entries.data)
                  [
                    AppPdf.cell(AppFormat.date(e.date)),
                    AppPdf.cell(
                      e.voucherNumber.isEmpty ? '-' : e.voucherNumber,
                    ),
                    AppPdf.cell(
                      [e.typeLabel, ?e.classificationName].join(' · '),
                    ),
                    AppPdf.cell(
                      AppFormat.number(
                        e.isSettlement ? e.amount : e.signedAmount,
                      ),
                      bold: true,
                      color: e.type == ShareholderEntryType.capitalWithdrawal
                          ? AppPdf.color(AppColors.error)
                          : null,
                    ),
                    AppPdf.cell(
                      e.hasBalance
                          ? AppFormat.number(e.capitalBalanceAfter)
                          : '—',
                    ),
                    AppPdf.cell(e.treasuryName.isEmpty ? '-' : e.treasuryName),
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
