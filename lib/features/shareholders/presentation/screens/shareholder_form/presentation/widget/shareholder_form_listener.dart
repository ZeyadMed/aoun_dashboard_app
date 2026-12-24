import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../shared/logic/shareholder_actions_bloc.dart';

/// نتيجة الحفظ: رسالة نجاح والرجوع، أو رسالة الخطأ من السيرفر.
class ShareholderFormListener extends StatelessWidget {
  const ShareholderFormListener({super.key, required this.child});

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
        AppSnack.success(
          context,
          message is String
              ? message
              : (state.data == ShareholderAction.create
                        ? 'shareholders.created'
                        : 'shareholders.updated')
                    .tr(),
        );
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRouter.shareholders);
        }
      },
      child: child,
    );
  }
}
