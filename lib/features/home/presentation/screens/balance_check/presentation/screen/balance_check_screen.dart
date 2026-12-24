import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/balance_check_bloc.dart';
import '../widget/balance_check_body.dart';
import '../widget/balance_check_listener.dart';

/// فحص التوازن المالي: الأصول − الالتزامات = 0. للأدمن بس (403 للمندوب).
class BalanceCheckScreen extends StatelessWidget {
  const BalanceCheckScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewBalanceCheck) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'home.balance.title'),
        body: NoPermissionView(),
      );
    }

    return BlocProvider<BalanceCheckBloc>(
      create: (_) =>
          getIt<BalanceCheckBloc>()..add(const LoadBalanceCheckEvent()),
      child: const BalanceCheckListener(
        child: Scaffold(
          appBar: CustomAppBar(title: 'home.balance.title'),
          body: BalanceCheckBody(),
        ),
      ),
    );
  }
}
