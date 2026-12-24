import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../representatives/presentation/shared/paged_search_body.dart';
import '../../../../../models/sub_account_model.dart';
import '../logic/sub_accounts_list_bloc.dart';
import 'sub_account_card.dart';

/// الليستة بكل حالاتها: Infinite scroll و RefreshIndicator.
class SubAccountsBody extends StatelessWidget {
  const SubAccountsBody({super.key});

  @override
  Widget build(BuildContext context) {
    final canManage = getIt<PermissionsService>().canManageSubAccounts;
    final filtered = context.select(
      (SubAccountsListBloc b) => b.filter.representativeId != null,
    );

    return PagedSearchBody<SubAccountsListBloc, SubAccount>(
      emptyTitle: 'sub_accounts.empty_title'.tr(),
      emptySubtitle:
          (filtered
                  ? 'sub_accounts.empty_filtered_sub'
                  : 'sub_accounts.empty_sub')
              .tr(),
      emptyIcon: Icons.account_tree_outlined,
      // مساحة للـ FAB عشان ميغطيش آخر كارت.
      bottomPadding: canManage ? 96 : 24,
      itemBuilder: (context, account) => SubAccountCard(
        account: account,
        canManage: canManage,
        onTap: () => context.push(
          AppRouter.subAccountStatementPath(account.id),
          extra: account,
        ),
      ),
    );
  }
}
