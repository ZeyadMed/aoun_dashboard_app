import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/enum/app_enums.dart';
import '../../../models/voucher_model.dart';

/// نصوص السند الجاهزة للعرض (الكارت، الإيصال، الـ PDF).
extension VoucherLabels on Voucher {
  /// "سند قبض" من السيرفر، وإلا الترجمة.
  String get typeLabel => (typeAr?.isNotEmpty ?? false) ? typeAr! : type.label;

  String get referenceLabel => (referenceTypeAr?.isNotEmpty ?? false)
      ? referenceTypeAr!
      : referenceType.label;

  /// اسم الطرف. مع المصروف/الإيراد من غير مندوب: "الإدارة".
  String? get partyDisplayName {
    if (partyName?.trim().isNotEmpty ?? false) return partyName!.trim();
    final isFinance =
        partyType == TreasuryPartyType.expense ||
        partyType == TreasuryPartyType.revenue;
    if (isFinance && partyId == null) return 'treasury_common.management'.tr();
    return null;
  }

  /// "partyTypeAr · partyName".
  String get partyLabel {
    final typeText = (partyTypeAr?.isNotEmpty ?? false)
        ? partyTypeAr!
        : partyType.label;
    final name = partyDisplayName;
    return name == null ? typeText : '$typeText · $name';
  }
}
