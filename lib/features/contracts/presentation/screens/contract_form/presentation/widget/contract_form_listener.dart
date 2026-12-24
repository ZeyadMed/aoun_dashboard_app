import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/contract_form_bloc.dart';

/// نتيجة الحفظ.
///
/// الإنشاء بيفتح تفاصيل العقد الجديد مكان الفورم. التعديل بيرجع
/// للتفاصيل، وهي بتحدّث نفسها عن طريق `ContractsChangeNotifier`. الخطأ
/// بيظهر برسالة السيرفر زي ما هي (المخزون مش كفاية، القسط الأخير
/// بالسالب، عقد ملغي...).
class ContractFormListener extends StatelessWidget {
  const ContractFormListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ContractFormBloc, ContractFormState>(
      listenWhen: (previous, current) => previous.status != current.status,
      listener: (context, state) {
        switch (state.status) {
          case Status.success:
            final isEdit = state.metadata['isEdit'] == true;
            final id = state.data?.id ?? 0;
            AppSnack.success(
              context,
              (isEdit ? 'contracts.updated_success' : 'contracts.created_success')
                  .tr(),
            );

            if (!isEdit && id > 0) {
              context.pushReplacement(AppRouter.contractDetailsPath(id));
            } else if (context.canPop()) {
              context.pop();
            } else {
              context.go(
                id > 0 ? AppRouter.contractDetailsPath(id) : AppRouter.contracts,
              );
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
