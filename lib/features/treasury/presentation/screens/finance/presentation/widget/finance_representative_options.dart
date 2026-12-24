import 'package:easy_localization/easy_localization.dart';

import '../../../../../../contracts/models/lookup_models.dart';

/// المناديب للفلتر والفورم: "الإدارة" (id = 0) أولهم دايماً — السيرفر
/// بيرجعها للأدمن، ولو مش موجودة بتتضاف.
List<LookupItem> financeRepresentativeOptions(ContractLookups? lookups) {
  final list = lookups?.representatives ?? const <LookupItem>[];
  if (list.any((r) => r.id == 0)) return list;
  return [LookupItem(id: 0, name: 'treasury_common.management'.tr()), ...list];
}

/// اسم المندوب برقمه: `0` أو `null` = الإدارة.
String financeRepresentativeName(
  ContractLookups? lookups,
  int? id, {
  String? fallback,
}) {
  if (id == null || id == 0) return 'treasury_common.management'.tr();
  return lookups?.nameOf(LookupType.representatives, id) ??
      fallback ??
      'treasury_common.representative'.tr();
}
