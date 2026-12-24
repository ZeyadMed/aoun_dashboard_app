import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/representative_model.dart';
import '../../../../shared/logic/sub_treasuries_bloc.dart';
import '../../../../shared/paged_search_body.dart';
import '../logic/representatives_list_bloc.dart';
import '../widget/representative_card.dart';
import '../widget/representatives_add_fab.dart';

/// ليستة المناديب — محتاجة `UserManagement` (Admin و GeneralManager).
///
/// الرصيد والمستحق في الكروت من `sub-treasuries` (طلب واحد للكل)، مربوطين
/// بالمندوب عن طريق `representativeId`.
class RepresentativesListScreen extends StatelessWidget {
  const RepresentativesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canManageRepresentatives) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'representatives.title'),
        body: NoPermissionView(),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<RepresentativesListBloc>(
          create: (_) =>
              getIt<RepresentativesListBloc>()..add(const LoadPageEvent()),
        ),
        BlocProvider<SubTreasuriesBloc>(
          create: (_) =>
              getIt<SubTreasuriesBloc>()..add(const LoadSubTreasuriesEvent()),
        ),
      ],
      child: const _RepresentativesListView(),
    );
  }
}

class _RepresentativesListView extends StatelessWidget {
  const _RepresentativesListView();

  @override
  Widget build(BuildContext context) {
    final permissions = getIt<PermissionsService>();

    return PagedSearchListener<RepresentativesListBloc, Representative>(
      child: Scaffold(
        appBar: CustomAppBar(
          title: 'representatives.title',
          actions: [
            if (permissions.canViewCommissionPayouts)
              IconButton(
                tooltip: 'representatives.payouts_title'.tr(),
                onPressed: () => context.push(AppRouter.commissionPayouts),
                icon: Icon(Icons.receipt_long_outlined, size: 24.sp),
              ),
          ],
        ),
        floatingActionButton: const RepresentativesAddFab(),
        body: Column(
          children: [
            PagedSearchToolbar<RepresentativesListBloc>(
              hintText: 'representatives.search_hint'.tr(),
            ),
            Expanded(
              child: PagedSearchBody<RepresentativesListBloc, Representative>(
                emptyTitle: 'representatives.empty_title'.tr(),
                emptySubtitle: 'representatives.empty_sub'.tr(),
                emptyIcon: Icons.badge_outlined,
                // مساحة للـ FAB عشان ميغطيش آخر كارت.
                bottomPadding: 96,
                itemBuilder: (context, rep) => RepresentativeCard(
                  representative: rep,
                  onTap: () =>
                      context.push(AppRouter.representativeDetailsPath(rep.id)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
