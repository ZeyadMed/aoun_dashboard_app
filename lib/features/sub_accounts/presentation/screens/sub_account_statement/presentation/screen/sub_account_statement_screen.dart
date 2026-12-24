import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/sub_account_model.dart';
import '../../../../shared/logic/sub_account_actions_bloc.dart';
import '../logic/sub_account_statement_bloc.dart';
import '../widget/sub_account_statement_app_bar_actions.dart';
import '../widget/sub_account_statement_body.dart';
import '../widget/sub_account_statement_listener.dart';

/// كشف حساب فرعي — `SubAccounts.View`. الـ Header (الحساب ورصيده)، وأزرار
/// صرف / توريد / تحويل، و Timeline السندات.
///
/// بعد أي عملية الكشف كله بيتحمّل من جديد.
class SubAccountStatementScreen extends StatelessWidget {
  const SubAccountStatementScreen({
    super.key,
    required this.subAccountId,
    this.initial,
  });

  final int subAccountId;

  /// الحساب من الليستة — الـ Header بيظهر على طول.
  final SubAccount? initial;

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewSubAccounts) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'sub_accounts.statement_title'),
        body: NoPermissionView(),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<SubAccountStatementBloc>(
          create: (_) => getIt<SubAccountStatementBloc>(
            param1: subAccountId,
            param2: initial,
          )..add(const LoadPageEvent()),
        ),
        BlocProvider<SubAccountActionsBloc>(
          create: (_) => getIt<SubAccountActionsBloc>(),
        ),
      ],
      child: const _SubAccountStatementView(),
    );
  }
}

class _SubAccountStatementView extends StatelessWidget {
  const _SubAccountStatementView();

  @override
  Widget build(BuildContext context) {
    return SubAccountStatementListener(
      onAccountDeleted: () {
        if (context.canPop()) context.pop();
      },
      child: const Scaffold(
        appBar: CustomAppBar(
          title: 'sub_accounts.statement_title',
          actions: [SubAccountStatementAppBarActions()],
        ),
        body: SubAccountStatementBody(),
      ),
    );
  }
}
