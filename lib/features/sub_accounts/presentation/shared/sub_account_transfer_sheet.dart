import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/service_locator/init/init.dart';
import '../../../../core/widgets/widgets.dart';
import '../../models/sub_account_model.dart';
import '../../models/sub_account_transfer_model.dart';
import 'logic/sub_account_transfer_form_bloc.dart';
import 'sub_account_transfer_form.dart';

/// BottomSheet تحويل بين حسابين فرعيين — جديد (و[source] متحدد كمصدر لو
/// اتفتح من كشف حساب) أو تعديل [transfer].
///
/// الليستة وأي كشف مفتوح بيتحدّثوا لوحدهم.
abstract final class SubAccountTransferSheet {
  const SubAccountTransferSheet._();

  static Future<void> show(
    BuildContext context, {
    SubAccount? source,
    SubAccountTransfer? transfer,
  }) async {
    final message = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider<SubAccountTransferFormBloc>(
        create: (_) => getIt<SubAccountTransferFormBloc>(),
        child: SubAccountTransferForm(source: source, transfer: transfer),
      ),
    );

    if (message != null && context.mounted) {
      AppSnack.success(
        context,
        message.isNotEmpty
            ? message
            : (transfer == null
                      ? 'sub_accounts.transfer_created'
                      : 'sub_accounts.transfer_updated')
                  .tr(),
      );
    }
  }
}
