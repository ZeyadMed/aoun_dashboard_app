import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../contracts/models/lookup_models.dart';
import '../../../../../../contracts/presentation/shared/logic/contract_lookups_bloc.dart';
import '../../../../../models/finance_entry_model.dart';
import '../../../../shared/logic/treasuries_bloc.dart';
import '../../../../shared/logic/treasury_actions_bloc.dart';
import '../widget/finance_add_fab.dart';
import '../widget/finance_listener.dart';
import '../widget/finance_tab.dart';
import '../widget/finance_tab_bar.dart';

/// المصروفات والإيرادات — شاشة واحدة بتبويبين. القراءة `Treasury.View`،
/// والإضافة والتعديل والحذف `Vouchers.FullAccess`.
class FinanceScreen extends StatelessWidget {
  const FinanceScreen({super.key, this.initialKind = FinanceKind.expense});

  final FinanceKind initialKind;

  @override
  Widget build(BuildContext context) {
    final permissions = getIt<PermissionsService>();
    if (!permissions.canViewTreasury) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'finance.title'),
        body: NoPermissionView(),
      );
    }

    return MultiBlocProvider(
      providers: [
        // الخزن: لفلتر الخزنة ولـ picker الفورم.
        BlocProvider<TreasuriesBloc>(
          create: (_) =>
              getIt<TreasuriesBloc>()..add(const LoadTreasuriesEvent()),
        ),
        // المناديب ("الإدارة" أولهم): للأدمن بس.
        BlocProvider<ContractLookupsBloc>(
          create: (_) {
            final bloc = getIt<ContractLookupsBloc>();
            if (permissions.canAssignFinanceRepresentative) {
              bloc.add(
                const LoadContractLookupsEvent({LookupType.representatives}),
              );
            }
            return bloc;
          },
        ),
        // الحذف بالسحب.
        BlocProvider<TreasuryActionsBloc>(
          create: (_) => getIt<TreasuryActionsBloc>(),
        ),
      ],
      child: _FinanceView(initialKind: initialKind),
    );
  }
}

class _FinanceView extends StatelessWidget {
  const _FinanceView({required this.initialKind});

  final FinanceKind initialKind;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: FinanceKind.values.length,
      initialIndex: initialKind.index,
      child: FinanceListener(
        child: Scaffold(
          appBar: const CustomAppBar(title: 'finance.title'),
          floatingActionButton: getIt<PermissionsService>().canManageVouchers
              ? const FinanceAddFab()
              : null,
          body: Column(
            children: [
              const FinanceTabBar(),
              Expanded(
                child: TabBarView(
                  children: [
                    for (final kind in FinanceKind.values)
                      FinanceTab(kind: kind),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
