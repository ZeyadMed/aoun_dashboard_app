import 'package:easy_localization/easy_localization.dart';

import '../../../../../core/helpers/helpers.dart';
import 'client_reminders.dart';

/// بتبني رسايل الواتساب ومتفتحش تطبيقات بنفسها.
abstract final class ClientReminderMessage {
  const ClientReminderMessage._();

  /// تذكير بعقد واحد: المتأخر (لو فيه)، والمتبقي، والمندوب.
  static String contract({
    required String clientName,
    required ContractReminder contract,
  }) => [
    _t('greeting', {'name': clientName}),
    _t('contract_intro', {'contract': contractTitle(contract)}),
    if (contract.overdue > 0)
      _t('overdue', {'amount': AppFormat.money(contract.overdue)}),
    _t('remaining', {'amount': AppFormat.money(contract.remaining)}),
    _t('representative', {
      'name': representativeName(contract.representativeName),
    }),
    _t('closing', {'app': 'app.name'.tr()}),
  ].join('\n');

  /// تذكير بإجمالي المتأخرات على كل عقود العميل عند مندوب واحد.
  static String total({
    required String clientName,
    required RepresentativeReminder group,
  }) => [
    _t('greeting', {'name': clientName}),
    _t('total_intro'),
    for (final contract in group.overdueContracts)
      _t('contract_line', {
        'contract': contractTitle(contract),
        'amount': AppFormat.money(contract.overdue),
      }),
    _t('total_overdue', {'amount': AppFormat.money(group.overdue)}),
    _t('total_remaining', {'amount': AppFormat.money(group.remaining)}),
    _t('representative', {'name': representativeName(group.representativeName)}),
    _t('closing', {'app': 'app.name'.tr()}),
  ].join('\n');

  /// `عقد رقم 12 (ثلاجة، غسالة)`.
  static String contractTitle(ContractReminder contract) {
    final number = _t('contract_no', {'id': '${contract.contractId}'});
    final products = contract.productNames;
    return products == null ? number : '$number ($products)';
  }

  static String representativeName(String? name) =>
      name ?? _t('management');

  static String _t(String key, [Map<String, String>? args]) =>
      'client_reminder.$key'.tr(namedArgs: args);
}
