import 'dart:convert';
import 'dart:io';

import 'package:aoun_dashboard_app/core/enum/app_enums.dart';
import 'package:aoun_dashboard_app/core/params/params.dart';
import 'package:aoun_dashboard_app/features/shareholders/models/shareholder_model.dart';
import 'package:aoun_dashboard_app/features/shareholders/models/statement_models.dart';
import 'package:aoun_dashboard_app/features/shareholders/presentation/screens/company_statement/presentation/widget/company_statement_pdf.dart';
import 'package:aoun_dashboard_app/features/shareholders/presentation/screens/shareholder_details/presentation/widget/shareholder_statement_pdf.dart';
import 'package:aoun_dashboard_app/features/sub_accounts/models/sub_account_model.dart';
import 'package:aoun_dashboard_app/features/sub_accounts/models/sub_account_voucher_model.dart';
import 'package:aoun_dashboard_app/features/sub_accounts/presentation/shared/sub_accounts_pdf.dart';
import 'package:easy_localization/src/localization.dart';
import 'package:easy_localization/src/translations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

/// `PDF_OUT=/path flutter test test/pdf_reports_test.dart` بيحفظ الملفات
/// عشان تتشاف بالعين.
Future<void> _save(String name, List<int> bytes) async {
  expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  final out = Platform.environment['PDF_OUT'];
  if (out != null) File('$out/$name.pdf').writeAsBytesSync(bytes);
}

CompanyStatementEntry _entry(
  TreasuryReferenceType type, {
  String voucher = 'Receipt',
  int id = 1,
  String? notes,
}) => CompanyStatementEntry(
  id: id,
  date: DateTime(2026, 12, 20),
  voucherType: voucher,
  amount: 1500,
  balanceAfter: 90000,
  referenceType: type,
  notes: notes,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('en');
    final json = jsonDecode(
      File('assets/translations/ar.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    Localization.load(const Locale('ar'), translations: Translations(json));
  });

  test('تصنيف حركات كشف الشركة', () {
    expect(
      _entry(TreasuryReferenceType.companyCapitalAdjustment).kind,
      CompanyEntryKind.deposit,
    );
    expect(
      _entry(TreasuryReferenceType.transferOut, voucher: 'Payment').kind,
      CompanyEntryKind.withdrawal,
    );
    for (final type in [
      TreasuryReferenceType.companyProfitShare,
      TreasuryReferenceType.profitDistribution,
      TreasuryReferenceType.profitAccrual,
      TreasuryReferenceType.shareholderProfitCapitalization,
    ]) {
      expect(_entry(type).kind, CompanyEntryKind.profit, reason: type.name);
    }
  });

  test('PDF الحسابات الفرعية: ملخص وكل حساب لوحده (وجدول أطول من 20 صفحة)',
      () async {
    SubAccountStatement account(int id, num balance, int vouchers) =>
        SubAccountStatement(
          account: SubAccount(
            id: id,
            name: 'حساب محمود $id',
            phoneNumber: id.isEven ? '+966512345678' : '01012345678',
            balance: balance,
          ),
          vouchers: PaginatedResponse(
            data: [
              for (var i = 0; i < vouchers; i++)
                SubAccountVoucher(
                  id: i,
                  type: i.isEven ? VoucherType.receipt : VoucherType.payment,
                  amount: 250.5 + i,
                  balanceAfter: balance,
                  date: DateTime(2026, 12, 1),
                  treasuryId: i % 5 == 0 ? null : 3,
                  treasuryName: 'الخزنة الرئيسية',
                  notes: i.isEven ? 'دفعة من حساب شهر ديسمبر' : null,
                ),
            ],
          ),
        );
    await _save(
      'sub-accounts',
      await SubAccountsPdf.build([
        account(1, 1500, 4),
        account(2, -300, 900),
        account(3, 0, 0),
      ]),
    );
  });

  test('PDF المساهم فيه الملاحظات', () async {
    await _save(
      'shareholder',
      await ShareholderStatementPdf.build(
        ShareholderStatement(
          shareholder: const Shareholder(
            id: 1,
            name: 'أحمد علي',
            phoneNumber: '+96550123456',
            notes: 'شريك من سنة 2024 بنسبة متفق عليها',
          ),
          entries: PaginatedResponse(
            data: [
              ShareholderStatementEntry(
                id: 1,
                date: DateTime(2026, 12, 1),
                amount: 50000,
                notes: 'إيداع نقدي في الفرع الرئيسي',
              ),
              ShareholderStatementEntry(
                id: 2,
                date: DateTime(2026, 12, 9),
                amount: 100,
                notes: 'ملاحظة طويلة ' * 200,
              ),
            ],
          ),
        ),
        const ShareholderStatementFilter(),
      ),
    );
  });

  test('PDF كشف الشركة', () async {
    await _save(
      'company',
      await CompanyStatementPdf.build(
        CompanyStatement(
          currentBalance: 90000,
          entries: PaginatedResponse(
            data: [
              _entry(
                TreasuryReferenceType.companyCapitalAdjustment,
                notes: 'إيداع من صاحب الشركة',
              ),
              _entry(TreasuryReferenceType.companyProfitShare, id: 2),
              _entry(
                TreasuryReferenceType.transferOut,
                voucher: 'Payment',
                id: 3,
              ),
            ],
          ),
        ),
        const CompanyStatementFilter(),
      ),
    );
  });
}
