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
import '../../../../../../contracts/presentation/shared/logic/contract_lookups_bloc.dart';
import '../../../../../../representatives/presentation/shared/paged_search_body.dart';
import '../../../../shared/logic/sub_account_actions_bloc.dart';
import '../logic/sub_accounts_list_bloc.dart';
import '../widget/sub_accounts_add_fab.dart';
import '../widget/sub_accounts_body.dart';
import '../widget/sub_accounts_filters.dart';
import '../widget/sub_accounts_list_listener.dart';
import '../widget/sub_accounts_share_action.dart';

/// ليستة الحسابات الفرعية — `SubAccounts.View`. المندوب بيشوف حساباته
/// بس ومفيش فلتر مالك.
class SubAccountsListScreen extends StatelessWidget {
  const SubAccountsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final permissions = getIt<PermissionsService>();
    if (!permissions.canViewSubAccounts) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'sub_accounts.title'),
        body: NoPermissionView(),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<SubAccountsListBloc>(
          create: (_) =>
              getIt<SubAccountsListBloc>()..add(const LoadPageEvent()),
        ),
        BlocProvider<SubAccountActionsBloc>(
          create: (_) => getIt<SubAccountActionsBloc>(),
        ),
        // المناديب لفلتر "مندوب…" — للأدمن بس (بتتحمّل لما الشيت تتفتح).
        BlocProvider<ContractLookupsBloc>(
          create: (_) => getIt<ContractLookupsBloc>(),
        ),
      ],
      child: const _SubAccountsListView(),
    );
  }
}

class _SubAccountsListView extends StatelessWidget {
  const _SubAccountsListView();

  @override
  Widget build(BuildContext context) {
    return SubAccountsListListener(
      child: Scaffold(
        appBar: CustomAppBar(
          title: 'sub_accounts.title',
          actions: [
            IconButton(
              tooltip: 'sub_accounts.transfers'.tr(),
              onPressed: () => context.push(AppRouter.subAccountTransfers),
              icon: Icon(Icons.swap_horiz_rounded, size: 24.sp),
            ),
            IconButton(
              tooltip: 'sub_accounts.all_vouchers'.tr(),
              onPressed: () => context.push(AppRouter.subAccountVouchers),
              icon: Icon(Icons.receipt_long_outlined, size: 24.sp),
            ),
            const SubAccountsShareAction(),
          ],
        ),
        floatingActionButton: const SubAccountsAddFab(),
        body: Column(
          children: [
            PagedSearchToolbar<SubAccountsListBloc>(
              hintText: 'sub_accounts.search_hint'.tr(),
            ),
            const SubAccountsFilters(),
            const Expanded(child: SubAccountsBody()),
          ],
        ),
      ),
    );
  }
}
