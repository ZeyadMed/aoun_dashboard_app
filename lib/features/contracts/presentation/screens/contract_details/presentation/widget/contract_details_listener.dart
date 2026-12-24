import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/contract_actions_bloc.dart';
import '../logic/contract_details_bloc.dart';

/// الرسايل والتنقّل الناتجة عن أكشنز العقد والدفعات وتحديث البيانات.
///
/// بعد الإلغاء أو حذف دفعة أو إلغاء دفعات قسط التفاصيل بتتحمّل تاني
/// لوحدها (عن طريق `ContractsChangeNotifier`)، وبعد حذف العقد الشاشة
/// بتتقفل.
class ContractDetailsListener extends StatelessWidget {
  const ContractDetailsListener({super.key, required this.child});

  final Widget child;

  void _onAction(BuildContext context, ContractActionsState state) {
    if (state.status == Status.failure) {
      AppSnack.error(context, state.errorMessage ?? 'common.error'.tr());
      return;
    }

    if (state.status != Status.success) return;

    switch (state.data) {
      case ContractAction.cancel:
        AppSnack.success(context, 'contracts.cancelled_success'.tr());

      case ContractAction.delete:
        AppSnack.success(context, 'contracts.deleted_success'.tr());
        // الليستة وشاشة العميل بيشيلوا العقد لوحدهم.
        if (context.canPop()) {
          context.pop();
        } else {
          context.go(AppRouter.contracts);
        }

      // التفاصيل بتتحمّل تاني لوحدها (الأقساط اتوزعت من جديد).
      case ContractAction.deletePayment:
        AppSnack.success(context, 'installments.payment_deleted'.tr());

      case ContractAction.cancelInstallmentPayments:
        AppSnack.success(
          context,
          'installments.installment_payments_cancelled'.tr(),
        );

      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ContractActionsBloc, ContractActionsState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: _onAction,
        ),
        // تحديث (سحب أو بعد أكشن) فشل والبيانات القديمة لسه ظاهرة.
        BlocListener<ContractDetailsBloc, ContractDetailsState>(
          listenWhen: (previous, current) =>
              previous.status != current.status &&
              current.status == Status.failure &&
              current.data != null,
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
