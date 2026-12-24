import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../shared/logic/profit_actions_bloc.dart';
import '../logic/profit_preview_bloc.dart';
import '../widget/profit_distribution_body.dart';
import '../widget/profit_run_buttons.dart';
import '../widget/profit_run_listener.dart';

/// معاينة توزيع الأرباح، وتحت زرارين: تسوية الأرباح / إضافة الكل لرأس
/// المال.
class ProfitDistributionScreen extends StatelessWidget {
  const ProfitDistributionScreen({super.key});

  static const _title = 'shareholders.distribution_title';

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewShareholders) {
      return const Scaffold(
        appBar: CustomAppBar(title: _title),
        body: NoPermissionView(),
      );
    }
    return MultiBlocProvider(
      providers: [
        BlocProvider<ProfitPreviewBloc>(
          create: (_) =>
              getIt<ProfitPreviewBloc>()..add(const LoadReportEvent()),
        ),
        BlocProvider<ProfitActionsBloc>(
          create: (_) => getIt<ProfitActionsBloc>(),
        ),
      ],
      child: const ProfitRunListener(
        child: Scaffold(
          appBar: CustomAppBar(title: _title),
          body: ProfitDistributionBody(),
          bottomNavigationBar: ProfitRunButtons(),
        ),
      ),
    );
  }
}
