import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/app_user_form_bloc.dart';

/// نجاح الحفظ (رسالة ورجوع) أو رسالة السيرفر (الإيميل مستخدم مثلاً).
class AppUserFormListener extends StatelessWidget {
  const AppUserFormListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AppUserFormBloc, AppUserFormState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: (context, state) {
        switch (state.status) {
          case Status.success:
            final isEdit = state.metadata['isEdit'] == true;
            AppSnack.success(
              context,
              (isEdit ? 'app_users.updated' : 'app_users.created').tr(),
            );
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRouter.appUsers);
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
