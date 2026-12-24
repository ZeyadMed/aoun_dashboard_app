import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../logic/financial_separation_bloc.dart';
import '../widget/financial_separation_body.dart';
import '../widget/financial_separation_listener.dart';

/// الفصل المالي: صافي المركز المالي، والأصول، والالتزامات، ورأس المال.
///
/// المندوب بياخد 403 من السيرفر، فالشاشة مقفولة عليه.
class FinancialSeparationScreen extends StatelessWidget {
  const FinancialSeparationScreen({super.key});

  static const String _title = 'separation.title';

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewFinancialSeparation) {
      return const Scaffold(
        appBar: CustomAppBar(title: _title),
        body: NoPermissionView(),
      );
    }

    return BlocProvider<FinancialSeparationBloc>(
      create: (_) =>
          getIt<FinancialSeparationBloc>()
            ..add(const LoadFinancialSeparationEvent()),
      child: const FinancialSeparationListener(
        child: Scaffold(
          appBar: CustomAppBar(title: _title),
          body: FinancialSeparationBody(),
        ),
      ),
    );
  }
}
