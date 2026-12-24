import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../contracts/models/lookup_models.dart';
import '../../../../../../contracts/presentation/shared/logic/contract_lookups_bloc.dart';
import '../../../../../../contracts/presentation/shared/lookup_picker_sheet.dart';
import '../../../../../../treasury/presentation/screens/finance/presentation/widget/finance_option_sheet.dart';
import '../../../../../../treasury/presentation/screens/finance/presentation/widget/finance_representative_options.dart';
import '../../../../../models/purchase_invoice_model.dart';
import '../../../../shared/supplier_filter_chip.dart';
import '../logic/purchase_invoices_list_bloc.dart';

/// FilterChips: الحالة، والمورد، والمندوب (للأدمن بس، ومعاه "الإدارة").
class PurchaseInvoicesFilters extends StatelessWidget {
  const PurchaseInvoicesFilters({super.key});

  void _apply(BuildContext context, PurchaseInvoicesFilter filter) => context
      .read<PurchaseInvoicesListBloc>()
      .add(ChangePurchaseInvoicesFilterEvent(filter));

  Future<void> _pickStatus(
    BuildContext context,
    PurchaseInvoicesFilter filter,
  ) async {
    const statuses = PurchaseInvoiceStatus.selectable;
    final option = await FinanceOptionSheet.show(
      context,
      title: 'purchase_invoices.status_label'.tr(),
      selectedId: filter.status == null ? null : statuses.indexOf(filter.status!),
      options: [
        FinanceOption(null, 'common.all'.tr()),
        for (var i = 0; i < statuses.length; i++)
          FinanceOption(i, statuses[i].label),
      ],
    );
    if (option == null || !context.mounted) return;
    final index = option.id;
    _apply(
      context,
      filter.copyWith(status: () => index == null ? null : statuses[index]),
    );
  }

  Future<void> _pickSupplier(
    BuildContext context,
    PurchaseInvoicesFilter filter,
  ) async {
    final picked = await LookupPickerSheet.show(
      context,
      title: 'purchase_invoices.supplier'.tr(),
      type: LookupType.suppliers,
      selectedId: filter.supplierId,
      allowNone: true,
      noneLabel: 'purchase_invoices.all_suppliers'.tr(),
    );
    if (picked == null || !context.mounted) return;
    final supplier = picked.value;
    _apply(
      context,
      filter.copyWith(
        supplier: () =>
            supplier == null ? null : (id: supplier.id, name: supplier.name),
      ),
    );
  }

  Future<void> _pickRepresentative(
    BuildContext context,
    PurchaseInvoicesFilter filter,
  ) async {
    final lookups = context.read<ContractLookupsBloc>();
    final option = await FinanceOptionSheet.show(
      context,
      title: 'treasury_common.representative'.tr(),
      selectedId: filter.representativeId,
      loading: lookups.state.status == Status.loading,
      options: [
        FinanceOption(null, 'treasury_common.all_representatives'.tr()),
        for (final r in financeRepresentativeOptions(lookups.state.data))
          FinanceOption(r.id, r.name),
      ],
    );
    if (option == null || !context.mounted) return;
    _apply(context, filter.copyWith(representativeId: () => option.id));
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin =
        getIt<PermissionsService>().canAssignPurchaseRepresentative;

    return BlocBuilder<PurchaseInvoicesListBloc,
        PagedState<PurchaseInvoiceListItem>>(
      builder: (context, _) {
        final filter = context.read<PurchaseInvoicesListBloc>().filter;
        final status = filter.status;
        final repId = filter.representativeId;

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsetsDirectional.only(
            start: context.contentHorizontalPadding(16.w),
            end: context.contentHorizontalPadding(16.w),
            bottom: 8.h,
          ),
          child: Row(
            spacing: 8.w,
            children: [
              SupplierFilterChip(
                icon: Icons.flag_outlined,
                active: status != null,
                label: status?.label ?? 'purchase_invoices.all_statuses'.tr(),
                onTap: () => _pickStatus(context, filter),
                onClear: () =>
                    _apply(context, filter.copyWith(status: () => null)),
              ),
              SupplierFilterChip(
                icon: Icons.store_outlined,
                active: filter.supplierId != null,
                label: filter.supplierName ??
                    'purchase_invoices.all_suppliers'.tr(),
                onTap: () => _pickSupplier(context, filter),
                onClear: () =>
                    _apply(context, filter.copyWith(supplier: () => null)),
              ),
              if (isAdmin)
                BlocBuilder<ContractLookupsBloc, ContractLookupsState>(
                  builder: (context, lookups) => SupplierFilterChip(
                    icon: Icons.badge_outlined,
                    active: repId != null,
                    label: repId == null
                        ? 'treasury_common.all_representatives'.tr()
                        : financeRepresentativeName(lookups.data, repId),
                    onTap: () => _pickRepresentative(context, filter),
                    onClear: () => _apply(
                      context,
                      filter.copyWith(representativeId: () => null),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
