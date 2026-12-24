import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/auth_session.dart';
import '../logic/login_bloc.dart';

/// النجاح → الرئيسية، والفشل → رسالة السيرفر زي ما هي.
class LoginListener extends StatelessWidget {
  const LoginListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<LoginBloc, BaseState<AuthSession>>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        if (state.status == Status.success) {
          context.go(AppRouter.home);
        } else if (state.status == Status.failure) {
          AppSnack.error(context, state.errorMessage ?? 'common.error'.tr());
        }
      },
      child: child,
    );
  }
}
