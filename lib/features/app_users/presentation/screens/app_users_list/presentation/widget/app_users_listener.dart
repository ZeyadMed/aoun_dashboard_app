import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/app_user_actions_bloc.dart';
import '../logic/app_users_bloc.dart';

/// نتيجة الحذف (رسالة السيرفر لو فشل)، وفشل التحديث والليستة ظاهرة.
class AppUsersListener extends StatelessWidget {
  const AppUsersListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<AppUserActionsBloc, AppUserActionsState>(
          listenWhen: (p, c) => p.status != c.status,
          listener: (context, state) {
            switch (state.status) {
              case Status.success:
                AppSnack.success(context, 'app_users.deleted'.tr());
              case Status.failure:
                AppSnack.error(
                  context,
                  state.errorMessage ?? 'common.error'.tr(),
                );
              default:
                break;
            }
          },
        ),
        BlocListener<AppUsersBloc, AppUsersState>(
          listenWhen: (p, c) =>
              p.status != c.status &&
              c.status == Status.failure &&
              (c.data?.users.isNotEmpty ?? false),
          listener: (context, state) => AppSnack.error(
            context,
            state.errorMessage ?? 'common.error'.tr(),
          ),
        ),
      ],
      child: child,
    );
  }
}
