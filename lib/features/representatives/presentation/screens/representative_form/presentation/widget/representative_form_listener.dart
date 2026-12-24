import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/representative_form_bloc.dart';

/// نتيجة الحفظ: رسالة نجاح والرجوع، أو رسالة السيرفر ("يوجد مندوب آخر
/// بنفس رقم الهاتف." مثلاً).
class RepresentativeFormListener extends StatelessWidget {
  const RepresentativeFormListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<RepresentativeFormBloc, RepresentativeFormState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: (context, state) {
        switch (state.status) {
          case Status.success:
            final isEdit = state.metadata['isEdit'] == true;
            AppSnack.success(
              context,
              (isEdit ? 'representatives.updated' : 'representatives.created')
                  .tr(),
            );
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRouter.representatives);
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
