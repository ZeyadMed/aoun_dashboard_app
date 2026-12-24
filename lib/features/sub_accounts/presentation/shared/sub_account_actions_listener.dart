import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/enum/status.dart';
import '../../../../core/widgets/widgets.dart';
import 'logic/sub_account_actions_bloc.dart';

/// رسايل [SubAccountActionsBloc]:
/// - النجاح → رسالة السيرفر أو الافتراضية (الليستات بتتحدّث لوحدها).
/// - الفشل → رسالة السيرفر ("لا يمكن حذف حساب فرعي رصيده غير صفر."...).
///
/// [onAccountDeleted] بيتنادى بعد حذف حساب (كشف الحساب بيرجع).
class SubAccountActionsListener extends StatelessWidget {
  const SubAccountActionsListener({
    super.key,
    required this.child,
    this.onAccountDeleted,
  });

  final Widget child;
  final VoidCallback? onAccountDeleted;

  static String _fallback(SubAccountAction? action) => switch (action) {
    SubAccountAction.deleteAccount => 'sub_accounts.deleted',
    SubAccountAction.deleteVoucher => 'sub_accounts.voucher_deleted',
    SubAccountAction.deleteTransfer => 'sub_accounts.transfer_deleted',
    null => 'common.success',
  }.tr();

  @override
  Widget build(BuildContext context) {
    return BlocListener<SubAccountActionsBloc, SubAccountActionsState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: (context, state) {
        switch (state.status) {
          case Status.success:
            AppSnack.success(
              context,
              state.metadata['message'] as String? ?? _fallback(state.data),
            );
            if (state.data == SubAccountAction.deleteAccount) {
              onAccountDeleted?.call();
            }
          case Status.failure:
            AppSnack.error(context, state.errorMessage ?? 'common.error'.tr());
          default:
            break;
        }
      },
      child: child,
    );
  }
}
