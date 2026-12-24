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
import '../../../../../../representatives/presentation/shared/paged_search_body.dart';
import '../../../../../models/supplier_model.dart';
import '../../../../shared/logic/supplier_actions_bloc.dart';
import '../logic/suppliers_list_bloc.dart';
import '../widget/supplier_card.dart';
import '../widget/suppliers_add_fab.dart';
import '../widget/suppliers_list_listener.dart';
import '../widget/suppliers_summary_cards.dart';

/// قائمة الموردين — محتاجة `Suppliers.View` (كل الأدوار). المندوب بيشوف
/// كل الموردين بس الأرقام حسابه هو بس معاهم.
class SuppliersListScreen extends StatelessWidget {
  const SuppliersListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canViewSuppliers) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'suppliers.title'),
        body: NoPermissionView(),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<SuppliersListBloc>(
          create: (_) => getIt<SuppliersListBloc>()..add(const LoadPageEvent()),
        ),
        BlocProvider<SupplierActionsBloc>(
          create: (_) => getIt<SupplierActionsBloc>(),
        ),
      ],
      child: const _SuppliersListView(),
    );
  }
}

class _SuppliersListView extends StatelessWidget {
  const _SuppliersListView();

  @override
  Widget build(BuildContext context) {
    final permissions = getIt<PermissionsService>();

    return SuppliersListListener(
      child: Scaffold(
        appBar: CustomAppBar(
          title: 'suppliers.title',
          actions: [
            if (permissions.canViewPurchaseInvoices)
              IconButton(
                tooltip: 'purchase_invoices.title'.tr(),
                onPressed: () => context.push(AppRouter.purchaseInvoices),
                icon: Icon(Icons.receipt_long_outlined, size: 24.sp),
              ),
          ],
        ),
        floatingActionButton: const SuppliersAddFab(),
        body: Column(
          children: [
            PagedSearchToolbar<SuppliersListBloc>(
              hintText: 'suppliers.search_hint'.tr(),
            ),
            Expanded(
              child: PagedSearchBody<SuppliersListBloc, SupplierListItem>(
                emptyTitle: 'suppliers.empty_title'.tr(),
                emptySubtitle: 'suppliers.empty_sub'.tr(),
                emptyIcon: Icons.store_outlined,
                // مساحة للـ FAB عشان ميغطيش آخر كارت.
                bottomPadding: 96,
                header: const SuppliersSummaryCards(),
                itemBuilder: (context, item) => SupplierCard(
                  item: item,
                  onTap: () =>
                      context.push(AppRouter.supplierStatementPath(item.id)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
