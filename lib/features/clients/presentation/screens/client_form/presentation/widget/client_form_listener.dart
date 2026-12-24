import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/router/app_router.dart';
import '../logic/client_form_bloc.dart';
import '../../../../../../../core/widgets/widgets.dart';

/// نتيجة الحفظ: رسالة نجاح والرجوع، أو رسالة الخطأ من السيرفر
/// (زي "رقم الهاتف مستخدم بالفعل.").
///
/// الليستة وشاشة التفاصيل بيتحدّثوا لوحدهم عن طريق `ClientsChangeNotifier`.
class ClientFormListener extends StatelessWidget {
  const ClientFormListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ClientFormBloc, ClientFormState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        switch (state.status) {
          case Status.success:
            final isEdit = state.metadata['isEdit'] == true;
            AppSnack.success(
              context,
              (isEdit ? 'clients.updated_success' : 'clients.created_success')
                  .tr(),
            );
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(AppRouter.clients);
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
