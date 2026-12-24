import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/due_installments_bloc.dart';
import '../widget/due_installments_body.dart';
import '../widget/due_installments_listener.dart';

/// كل الأقساط المستحقة هذا الأسبوع — بتتفتح من زرار "عرض الكل" في الرئيسية.
class DueInstallmentsScreen extends StatelessWidget {
  const DueInstallmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewDashboard) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'home.due.title'),
        body: NoPermissionView(),
      );
    }

    return BlocProvider<DueInstallmentsBloc>(
      create: (_) =>
          getIt<DueInstallmentsBloc>()..add(const LoadDueInstallmentsEvent()),
      child: const DueInstallmentsListener(
        child: Scaffold(
          appBar: CustomAppBar(title: 'home.due.title'),
          body: DueInstallmentsBody(),
        ),
      ),
    );
  }
}
