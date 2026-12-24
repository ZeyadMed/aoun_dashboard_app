import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/commission_payout_model.dart';
import '../../../../shared/commission_payout_card.dart';
import '../../../../shared/logic/commission_payout_actions_bloc.dart';
import '../../../../shared/paged_search_body.dart';
import '../logic/commission_payouts_bloc.dart';

/// سجل صرف العمولات — `UserManagement` (مش ظاهر للمحاسب). التعديل
/// والحذف لـ `Treasury.FullAccess`.
class CommissionPayoutsScreen extends StatelessWidget {
  const CommissionPayoutsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewCommissionPayouts) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'representatives.payouts_title'),
        body: NoPermissionView(),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<CommissionPayoutsBloc>(
          create: (_) =>
              getIt<CommissionPayoutsBloc>()..add(const LoadPageEvent()),
        ),
        BlocProvider<CommissionPayoutActionsBloc>(
          create: (_) => getIt<CommissionPayoutActionsBloc>(),
        ),
      ],
      child: const _CommissionPayoutsView(),
    );
  }
}

class _CommissionPayoutsView extends StatelessWidget {
  const _CommissionPayoutsView();

  @override
  Widget build(BuildContext context) {
    final canManage = getIt<PermissionsService>().canPayCommission;

    return CommissionPayoutDeleteListener(
      child: PagedSearchListener<CommissionPayoutsBloc, CommissionPayout>(
        child: Scaffold(
          appBar: const CustomAppBar(title: 'representatives.payouts_title'),
          body: Column(
            children: [
              PagedSearchToolbar<CommissionPayoutsBloc>(
                hintText: 'representatives.payouts_search_hint'.tr(),
              ),
              Expanded(
                child: PagedSearchBody<CommissionPayoutsBloc, CommissionPayout>(
                  emptyTitle: 'representatives.no_payouts_title'.tr(),
                  emptySubtitle: 'representatives.no_payouts_sub'.tr(),
                  emptyIcon: Icons.receipt_outlined,
                  itemBuilder: (context, payout) => CommissionPayoutCard(
                    payout: payout,
                    canManage: canManage,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
