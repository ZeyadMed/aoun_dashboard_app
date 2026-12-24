import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../representatives/presentation/shared/paged_search_body.dart';
import '../../../../../models/sub_account_voucher_model.dart';
import '../../../../shared/sub_account_voucher_tile.dart';
import '../logic/sub_account_vouchers_bloc.dart';
import '../widget/sub_account_vouchers_type_filter.dart';

/// كل سندات الحسابات الفرعية — `SubAccounts.View`. بحث في اسم الحساب أو
/// موبايله، وفلتر النوع. الضغط على سند بيفتح كشف حسابه.
class SubAccountVouchersScreen extends StatelessWidget {
  const SubAccountVouchersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewSubAccounts) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'sub_accounts.vouchers_title'),
        body: NoPermissionView(),
      );
    }

    return BlocProvider<SubAccountVouchersBloc>(
      create: (_) =>
          getIt<SubAccountVouchersBloc>()..add(const LoadPageEvent()),
      child: const _SubAccountVouchersView(),
    );
  }
}

class _SubAccountVouchersView extends StatelessWidget {
  const _SubAccountVouchersView();

  @override
  Widget build(BuildContext context) {
    return PagedSearchListener<SubAccountVouchersBloc, SubAccountVoucher>(
      child: Scaffold(
        appBar: const CustomAppBar(title: 'sub_accounts.vouchers_title'),
        body: Column(
          children: [
            PagedSearchToolbar<SubAccountVouchersBloc>(
              hintText: 'sub_accounts.vouchers_search_hint'.tr(),
            ),
            const SubAccountVouchersTypeFilter(),
            Expanded(
              child: PagedSearchBody<SubAccountVouchersBloc, SubAccountVoucher>(
                emptyTitle: 'sub_accounts.vouchers_empty_title'.tr(),
                emptySubtitle: 'sub_accounts.vouchers_empty_sub'.tr(),
                emptyIcon: Icons.receipt_long_outlined,
                loadingHeight: 100,
                itemBuilder: (context, voucher) => SubAccountVoucherTile(
                  voucher: voucher,
                  showAccountName: true,
                  // من غير `extra`: رصيد الحساب مش معروف من السند.
                  onTap: () => context.push(
                    AppRouter.subAccountStatementPath(voucher.subAccountId),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
