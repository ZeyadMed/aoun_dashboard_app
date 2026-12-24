import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../../../../core/widgets/widgets.dart';

/// تأكيد الحذف — الحذف مينفعش يترجع.
abstract final class DeleteClientDialog {
  const DeleteClientDialog._();

  /// بترجع `true` لو المستخدم أكّد.
  static Future<bool> show(BuildContext context, {required String name}) =>
      AppConfirmDialog.show(
        context,
        title: 'clients.delete_confirm_title'.tr(),
        message: 'clients.delete_confirm_body'.tr(namedArgs: {'name': name}),
        confirmLabel: 'common.delete'.tr(),
      );
}
