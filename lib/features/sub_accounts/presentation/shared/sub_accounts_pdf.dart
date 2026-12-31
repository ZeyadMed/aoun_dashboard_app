import 'dart:typed_data';

import 'package:easy_localization/easy_localization.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../core/helpers/helpers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../models/sub_account_model.dart';
import '../../models/sub_account_voucher_model.dart';

/// كشوف الحسابات الفرعية كملف PDF (A4): صفحة ملخص بكل الحسابات، وبعدها كل
/// حساب لوحده من أول صفحة جديدة. حساب واحد → كشفه بس من غير ملخص.
abstract final class SubAccountsPdf {
  const SubAccountsPdf._();

  static Future<Uint8List> build(List<SubAccountStatement> statements) async {
    final title = 'sub_accounts.pdf_title'.tr();
    final doc = pw.Document(title: title, creator: 'app.name'.tr());
    final pageTheme = await AppPdf.pageTheme();

    pw.MultiPage page(List<pw.Widget> children) => pw.MultiPage(
      pageTheme: pageTheme,
      maxPages: AppPdf.maxPages,
      footer: AppPdf.pageFooter,
      build: (_) => children,
    );

    if (statements.length != 1) {
      doc.addPage(
        page(_summary(title, [for (final s in statements) s.account])),
      );
    }
    for (final statement in statements) {
      doc.addPage(page(_account(statement)));
    }
    return doc.save();
  }

  static List<pw.Widget> _summary(String title, List<SubAccount> accounts) {
    num sum(Iterable<SubAccount> list) =>
        list.fold<num>(0, (total, a) => total + a.balance);

    return [
      AppPdf.header(title),
      AppPdf.sectionTitle('sub_accounts.pdf_summary'.tr()),
      AppPdf.fieldsGrid([
        ('sub_accounts.pdf_count'.tr(), AppFormat.integer(accounts.length)),
        (
          'sub_accounts.pdf_total_has'.tr(),
          AppFormat.money(sum(accounts.where((a) => a.balance > 0))),
        ),
        (
          'sub_accounts.pdf_total_owed'.tr(),
          AppFormat.money(sum(accounts.where((a) => a.balance < 0)).abs()),
        ),
      ]),
      if (accounts.isEmpty)
        pw.Text('sub_accounts.empty_title'.tr(), style: AppPdfStyle.caption)
      else
        AppPdf.table(
          columns: [
            AppPdfColumn('sub_accounts.name'.tr(), flex: 3),
            AppPdfColumn('sub_accounts.phone'.tr(), flex: 2),
            AppPdfColumn('sub_accounts.owner'.tr(), flex: 2),
            AppPdfColumn('sub_accounts.balance'.tr(), flex: 2.4),
          ],
          rows: [
            for (final a in accounts)
              [
                AppPdf.cell(a.name, bold: true),
                AppPdf.cell(a.phoneNumber.isEmpty ? '-' : a.phoneNumber),
                AppPdf.cell(a.ownerName.isEmpty ? '-' : a.ownerName),
                AppPdf.cell(
                  _balance(a.balance),
                  bold: true,
                  color: _color(a.balance),
                ),
              ],
          ],
        ),
    ];
  }

  static List<pw.Widget> _account(SubAccountStatement statement) {
    final a = statement.account;
    final vouchers = statement.vouchers.data;

    return [
      AppPdf.header('${'sub_accounts.statement_title'.tr()}: ${a.name}'),
      AppPdf.sectionTitle('sub_accounts.pdf_account'.tr()),
      AppPdf.fieldsGrid([
        ('sub_accounts.name'.tr(), a.name),
        (
          'sub_accounts.phone'.tr(),
          a.phoneNumber.isEmpty ? '-' : a.phoneNumber,
        ),
        ('sub_accounts.owner'.tr(), a.ownerName.isEmpty ? '-' : a.ownerName),
        ('sub_accounts.balance'.tr(), _balance(a.balance)),
      ]),
      AppPdf.sectionTitle('sub_accounts.pdf_vouchers'.tr()),
      if (vouchers.isEmpty)
        pw.Text(
          'sub_accounts.statement_empty_title'.tr(),
          style: AppPdfStyle.caption,
        )
      else
        AppPdf.table(
          columns: [
            AppPdfColumn('sub_accounts.pdf_date'.tr(), flex: 1.9),
            AppPdfColumn('sub_accounts.voucher_type'.tr(), flex: 1.8),
            AppPdfColumn('sub_accounts.pdf_amount'.tr(), flex: 2),
            AppPdfColumn('sub_accounts.pdf_balance_after'.tr(), flex: 2),
            AppPdfColumn('sub_accounts.pdf_treasury'.tr(), flex: 2),
            AppPdfColumn('sub_accounts.pdf_notes'.tr(), flex: 3),
          ],
          rows: [
            for (final v in vouchers)
              [
                AppPdf.cell(AppFormat.date(v.date)),
                AppPdf.cell(
                  (v.isTransfer
                          ? 'sub_accounts.transfer_badge'
                          : v.isReceipt
                          ? 'sub_accounts.voucher_disburse'
                          : 'sub_accounts.voucher_collect')
                      .tr(),
                ),
                AppPdf.cell(
                  AppFormat.number(v.signedAmount),
                  bold: true,
                  color: _color(v.signedAmount),
                ),
                AppPdf.cell(AppFormat.number(v.balanceAfter)),
                AppPdf.cell(v.treasuryName ?? '-'),
                AppPdf.cell(AppPdf.notes(v.notes)),
              ],
          ],
        ),
    ];
  }

  /// `1,500 ج.م (عنده)` / `1,500 ج.م (له)`.
  static String _balance(num balance) {
    if (balance == 0) return AppFormat.money(0);
    final side = balance > 0 ? 'sub_accounts.has' : 'sub_accounts.owed';
    return '${AppFormat.money(balance.abs())} (${side.tr()})';
  }

  static PdfColor? _color(num value) => value == 0
      ? null
      : AppPdf.color(value > 0 ? AppColors.success : AppColors.error);
}
