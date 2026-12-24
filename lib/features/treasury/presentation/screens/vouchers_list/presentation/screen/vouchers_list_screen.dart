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
import '../../../../../models/voucher_model.dart';
import '../../../../shared/vouchers/voucher_card.dart';
import '../logic/vouchers_bloc.dart';
import '../widget/vouchers_list_listener.dart';
import '../widget/vouchers_sort_action.dart';
import '../widget/vouchers_type_filter.dart';

/// سندات القبض والصرف — `Treasury.View`. "سند جديد" لـ `Vouchers.FullAccess`.
class VouchersListScreen extends StatelessWidget {
  const VouchersListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewTreasury) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'vouchers.title'),
        body: NoPermissionView(),
      );
    }

    return BlocProvider<VouchersBloc>(
      create: (_) => getIt<VouchersBloc>()..add(const LoadPageEvent()),
      child: const _VouchersListView(),
    );
  }
}

class _VouchersListView extends StatelessWidget {
  const _VouchersListView();

  @override
  Widget build(BuildContext context) {
    final canManage = getIt<PermissionsService>().canManageVouchers;

    return VouchersListListener(
      child: Scaffold(
        appBar: const CustomAppBar(
          title: 'vouchers.title',
          actions: [VouchersSortAction()],
        ),
        floatingActionButton: canManage
            ? FloatingActionButton.extended(
                onPressed: () => context.push(AppRouter.voucherCreate),
                icon: const Icon(Icons.add),
                label: Text('vouchers.new'.tr()),
              )
            : null,
        body: Column(
          children: [
            PagedSearchToolbar<VouchersBloc>(
              hintText: 'vouchers.search_hint'.tr(),
            ),
            const VouchersTypeFilter(),
            Expanded(
              child: PagedSearchBody<VouchersBloc, Voucher>(
                emptyTitle: 'vouchers.empty_title'.tr(),
                emptySubtitle: 'vouchers.empty_sub'.tr(),
                emptyIcon: Icons.receipt_long_outlined,
                bottomPadding: canManage ? 96 : 24,
                itemBuilder: (context, voucher) => VoucherCard(
                  voucher: voucher,
                  onTap: () => context.push(
                    AppRouter.voucherDetailsPath(voucher.id),
                    extra: voucher,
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
