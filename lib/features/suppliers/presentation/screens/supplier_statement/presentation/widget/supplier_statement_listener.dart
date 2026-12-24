import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../shared/logic/supplier_actions_bloc.dart';
import '../logic/supplier_statement_bloc.dart';

/// - حذف المورد نجح → رسالة ورجوع (الليستة بتتحدّث لوحدها).
/// - حذف دفعة نجح → رسالة (الكشف بيتحدّث لوحده).
/// - أي حذف فشل → رسالة السيرفر.
/// - التحديث فشل والكشف القديم ظاهر → SnackBar.
class SupplierStatementListener extends StatelessWidget {
  const SupplierStatementListener({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<SupplierActionsBloc, SupplierActionsState>(
          listenWhen: (p, c) => p.status != c.status,
          listener: (context, state) {
            final message = state.metadata['message'] as String?;
            switch (state.status) {
              case Status.success
                  when state.data == SupplierAction.deleteSupplier:
                AppSnack.success(context, message ?? 'suppliers.deleted'.tr());
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRouter.suppliers);
                }
              case Status.success:
                AppSnack.success(
                  context,
                  message ?? 'suppliers.payment_deleted'.tr(),
                );
              case Status.failure:
                AppSnack.error(context, state.errorMessage ?? 'common.error'.tr());
              default:
                break;
            }
          },
        ),
        BlocListener<SupplierStatementBloc, SupplierStatementState>(
          listenWhen: (p, c) =>
              p.status != c.status &&
              c.status == Status.failure &&
              c.data != null,
          listener: (context, state) =>
              AppSnack.error(context, state.errorMessage ?? 'common.error'.tr()),
        ),
      ],
      child: child,
    );
  }
}
