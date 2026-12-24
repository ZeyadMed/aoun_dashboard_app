import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../contracts/models/lookup_models.dart';
import '../../../../../../contracts/presentation/shared/logic/contract_lookups_bloc.dart';
import '../../../../../../representatives/presentation/shared/paged_search_body.dart';
import '../../../../../models/purchase_invoice_model.dart';
import '../logic/purchase_invoices_list_bloc.dart';
import '../logic/purchase_invoices_summary_bloc.dart';
import '../widget/purchase_invoice_card.dart';
import '../widget/purchase_invoices_add_fab.dart';
import '../widget/purchase_invoices_filters.dart';
import '../widget/purchase_invoices_summary_cards.dart';

/// قائمة فواتير الشراء — محتاجة `PurchaseInvoices.View`. المندوب بيشوف
/// فواتيره هو بس، والملخص للأدمن بس.
class PurchaseInvoicesListScreen extends StatelessWidget {
  const PurchaseInvoicesListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final permissions = getIt<PermissionsService>();
    if (!permissions.canViewPurchaseInvoices) {
      return const Scaffold(
        appBar: CustomAppBar(title: 'purchase_invoices.title'),
        body: NoPermissionView(),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider<PurchaseInvoicesListBloc>(
          create: (_) =>
              getIt<PurchaseInvoicesListBloc>()..add(const LoadPageEvent()),
        ),
        if (permissions.canViewPurchaseInvoicesSummary)
          BlocProvider<PurchaseInvoicesSummaryBloc>(
            create: (_) =>
                getIt<PurchaseInvoicesSummaryBloc>()
                  ..add(const LoadPurchaseInvoicesSummaryEvent()),
          ),
        // الموردين (فلتر المورد) بيتحمّلوا أول ما الشيت تتفتح.
        BlocProvider<ContractLookupsBloc>(
          create: (_) {
            final bloc = getIt<ContractLookupsBloc>();
            if (permissions.canAssignPurchaseRepresentative) {
              bloc.add(
                const LoadContractLookupsEvent({LookupType.representatives}),
              );
            }
            return bloc;
          },
        ),
      ],
      child: const _PurchaseInvoicesListView(),
    );
  }
}

class _PurchaseInvoicesListView extends StatelessWidget {
  const _PurchaseInvoicesListView();

  @override
  Widget build(BuildContext context) {
    final showSummary =
        getIt<PermissionsService>().canViewPurchaseInvoicesSummary;

    return PagedSearchListener<
      PurchaseInvoicesListBloc,
      PurchaseInvoiceListItem
    >(
      child: Scaffold(
        appBar: const CustomAppBar(title: 'purchase_invoices.title'),
        floatingActionButton: const PurchaseInvoicesAddFab(),
        body: Column(
          children: [
            PagedSearchToolbar<PurchaseInvoicesListBloc>(
              hintText: 'purchase_invoices.search_hint'.tr(),
            ),
            const PurchaseInvoicesFilters(),
            Expanded(
              child:
                  PagedSearchBody<
                    PurchaseInvoicesListBloc,
                    PurchaseInvoiceListItem
                  >(
                    emptyTitle: 'purchase_invoices.empty_title'.tr(),
                    emptySubtitle: 'purchase_invoices.empty_sub'.tr(),
                    emptyIcon: Icons.receipt_long_outlined,
                    bottomPadding: 96,
                    header: showSummary
                        ? const PurchaseInvoicesSummaryCards()
                        : null,
                    itemBuilder: (context, item) => PurchaseInvoiceCard(
                      invoice: item,
                      onTap: () => context.push(
                        AppRouter.purchaseInvoiceDetailsPath(item.id),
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
