import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../contracts/presentation/shared/logic/contract_lookups_bloc.dart';
import '../logic/monthly_profits_bloc.dart';
import '../widget/monthly_profits_body.dart';
import '../widget/monthly_profits_filter_bar.dart';
import '../widget/monthly_profits_listener.dart';

/// الأرباح الشهرية: خزن الأرباح، ملخص السنة، والشهور.
///
/// الأدمن بيفلتر بالمندوب (الكل / الإدارة / مندوب)، والمندوب بيشوف
/// أرباحه هو بس.
class MonthlyProfitsScreen extends StatelessWidget {
  const MonthlyProfitsScreen({super.key});

  static const String _title = 'profits.title';

  @override
  Widget build(BuildContext context) {
    final permissions = getIt<PermissionsService>();
    if (!permissions.canViewTreasury) {
      return const Scaffold(
        appBar: CustomAppBar(title: _title),
        body: NoPermissionView(),
      );
    }

    final canFilter = !permissions.isRepresentative;
    return MultiBlocProvider(
      providers: [
        BlocProvider<MonthlyProfitsBloc>(
          create: (_) =>
              getIt<MonthlyProfitsBloc>()..add(const LoadMonthlyProfitsEvent()),
        ),
        // قايمة المناديب (فيها "الإدارة") — للأدمن بس.
        if (canFilter)
          BlocProvider<ContractLookupsBloc>(
            create: (_) => getIt<ContractLookupsBloc>(),
          ),
      ],
      child: MonthlyProfitsListener(
        child: Scaffold(
          appBar: CustomAppBar(
            title: _title,
            bottom: MonthlyProfitsFilterBar(canFilterRepresentative: canFilter),
          ),
          body: MonthlyProfitsBody(isRepresentative: !canFilter),
        ),
      ),
    );
  }
}
