import 'package:easy_localization/easy_localization.dart';

import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../models/statement_models.dart';

/// عنوان حركة كشف الشركة حسب `referenceType` (زي الداشبورد).
String companyEntryTitle(CompanyStatementEntry e) {
  final name = e.shareholderName;
  final treasury = e.counterpartyTreasuryName;
  return switch (e.referenceType) {
    TreasuryReferenceType.profitDistribution =>
      e.referenceId == null
          ? 'shareholders.company_entry.settlement_plain'.tr()
          : 'shareholders.company_entry.settlement'.tr(
              namedArgs: {'id': '${e.referenceId}'},
            ),
    TreasuryReferenceType.companyProfitShare ||
    TreasuryReferenceType.profitAccrual =>
      name.isEmpty
          ? 'shareholders.company_entry.profit_share_plain'.tr()
          : 'shareholders.company_entry.profit_share'.tr(
              namedArgs: {'name': name},
            ),
    TreasuryReferenceType.shareholderProfitCapitalization =>
      'shareholders.company_entry.capitalization'.tr(
        namedArgs: {'name': name.isEmpty ? '-' : name},
      ),
    TreasuryReferenceType.transferIn =>
      'shareholders.company_entry.transfer_in'.tr(
        namedArgs: {'treasury': treasury.isEmpty ? '-' : treasury},
      ),
    TreasuryReferenceType.transferOut =>
      'shareholders.company_entry.transfer_out'.tr(
        namedArgs: {'treasury': treasury.isEmpty ? '-' : treasury},
      ),
    TreasuryReferenceType.companyCapitalAdjustment ||
    TreasuryReferenceType.unknown =>
      (e.isIncoming
              ? 'shareholders.company_entry.deposit'
              : 'shareholders.company_entry.withdrawal')
          .tr(),
    _ => e.referenceType.label,
  };
}
