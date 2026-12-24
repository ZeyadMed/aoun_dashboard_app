import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../shared/logic/shareholder_actions_bloc.dart';

/// نتيجة أكشنز الشاشة نفسها (حذف المساهم، وحذف حركة رأس مال). الإيداع
/// والرسملة ليهم شيتات بـ bloc خاص بيها.
class ShareholderDetailsListener extends StatelessWidget {
  const ShareholderDetailsListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ShareholderActionsBloc, ShareholderActionsState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: (context, state) {
        if (state.status == Status.failure) {
          AppSnack.error(context, state.errorMessage ?? 'common.error'.tr());
          return;
        }
        if (state.status != Status.success) return;

        final message = context.read<ShareholderActionsBloc>().result;
        switch (state.data) {
          case ShareholderAction.delete:
            AppSnack.success(
              context,
              message is String ? message : 'shareholders.deleted'.tr(),
            );
            context.pop();
          case ShareholderAction.deleteCapital:
            AppSnack.success(
              context,
              message is String
                  ? message
                  : 'shareholders.movement_deleted'.tr(),
            );
          default:
            break;
        }
      },
      child: child,
    );
  }
}
