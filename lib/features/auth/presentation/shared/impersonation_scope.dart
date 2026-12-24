import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../core/enum/status.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/service_locator/init/init.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';
import 'logic/impersonation_bloc.dart';

/// بيوفّر [ImpersonationBloc] للشاشة، وبيسمع لنتيجته:
/// النجاح → الرئيسية (القوايم بتتبني من جديد بصلاحيات المندوب)، والفشل →
/// رسالة السيرفر ("ارجع لحسابك أولاً قبل الدخول بحساب مندوب آخر." مثلاً).
class ImpersonationScope extends StatelessWidget {
  const ImpersonationScope({super.key, required this.child});

  final Widget child;

  /// تأكيد ("الدخول بحساب محمد علي لمدة ساعتين؟") وبعدين الدخول.
  ///
  /// [context] لازم يبقى تحت [ImpersonationScope].
  static Future<void> start(
    BuildContext context, {
    required String userId,
    required String name,
  }) async {
    final bloc = context.read<ImpersonationBloc>();
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'auth.impersonate'.tr(),
      message: 'auth.impersonate_confirm'.tr(namedArgs: {'name': name}),
      confirmLabel: 'auth.impersonate'.tr(),
      color: AppColors.warning,
    );
    if (confirmed) {
      bloc.add(StartImpersonationEvent(userId: userId, displayName: name));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ImpersonationBloc>(
      create: (_) => getIt<ImpersonationBloc>(),
      child: BlocListener<ImpersonationBloc, BaseState<void>>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: (context, state) {
          switch (state.status) {
            case Status.success:
              context.go(AppRouter.home);
            case Status.failure:
              AppSnack.error(context, state.errorMessage ?? 'common.error'.tr());
            default:
              break;
          }
        },
        child: child,
      ),
    );
  }
}

/// مؤشر تحميل بيغطّي الشاشة أثناء طلب الدخول بحساب مندوب.
class ImpersonationBusyOverlay extends StatelessWidget {
  const ImpersonationBusyOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ImpersonationBloc, BaseState<void>>(
      buildWhen: (p, c) => p.status != c.status,
      builder: (context, state) {
        if (state.status != Status.loading) return const SizedBox.shrink();
        return const ColoredBox(
          color: Colors.black26,
          child: Center(child: CircularProgressIndicator.adaptive()),
        );
      },
    );
  }
}
