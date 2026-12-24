import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../contracts/presentation/shared/logic/contract_lookups_bloc.dart';
import '../../../../../../treasury/presentation/screens/finance/presentation/widget/finance_option_sheet.dart';
import '../../../../../../treasury/presentation/screens/finance/presentation/widget/finance_representative_options.dart';
import '../../../../../models/supplier_statement_model.dart';
import '../../../../shared/supplier_filter_chip.dart';
import '../logic/supplier_statement_bloc.dart';

/// الفترة (showDateRangePicker)، و"الحساب" للأدمن (الكل / الإدارة /
/// مندوب)، وSwitch "إظهار المسودات".
class SupplierStatementFilters extends StatelessWidget {
  const SupplierStatementFilters({super.key});

  void _apply(BuildContext context, SupplierStatementFilter filter) => context
      .read<SupplierStatementBloc>()
      .add(ChangeSupplierStatementFilterEvent(filter));

  Future<void> _pickPeriod(
    BuildContext context,
    SupplierStatementFilter filter,
  ) async {
    final now = DateTime.now();
    final from = filter.from;
    final to = filter.to;
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1, 12, 31),
      initialDateRange: from != null && to != null
          ? DateTimeRange(start: from, end: to)
          : null,
    );
    if (range == null || !context.mounted) return;
    _apply(
      context,
      filter.copyWith(from: () => range.start, to: () => range.end),
    );
  }

  Future<void> _pickAccount(
    BuildContext context,
    SupplierStatementFilter filter,
  ) async {
    final lookups = context.read<ContractLookupsBloc>();
    final option = await FinanceOptionSheet.show(
      context,
      title: 'suppliers.account'.tr(),
      selectedId: filter.representativeId,
      loading: lookups.state.status == Status.loading,
      options: [
        FinanceOption(null, 'suppliers.account_all'.tr()),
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

    return BlocBuilder<SupplierStatementBloc, SupplierStatementState>(
      buildWhen: (p, c) => p.metadata['filter'] != c.metadata['filter'],
      builder: (context, _) {
        final filter = context.read<SupplierStatementBloc>().filter;
        final hasPeriod = filter.from != null || filter.to != null;
        final repId = filter.representativeId;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8.w,
              runSpacing: 6.h,
              children: [
                SupplierFilterChip(
                  icon: Icons.date_range_outlined,
                  active: hasPeriod,
                  label: hasPeriod
                      ? '${AppFormat.date(filter.from)} - ${AppFormat.date(filter.to)}'
                      : 'suppliers.all_periods'.tr(),
                  onTap: () => _pickPeriod(context, filter),
                  onClear: () => _apply(
                    context,
                    filter.copyWith(from: () => null, to: () => null),
                  ),
                ),
                if (isAdmin)
                  BlocBuilder<ContractLookupsBloc, ContractLookupsState>(
                    builder: (context, lookups) => SupplierFilterChip(
                      icon: Icons.badge_outlined,
                      active: repId != null,
                      label: repId == null
                          ? 'suppliers.account_all'.tr()
                          : financeRepresentativeName(lookups.data, repId),
                      onTap: () => _pickAccount(context, filter),
                      onClear: () => _apply(
                        context,
                        filter.copyWith(representativeId: () => null),
                      ),
                    ),
                  ),
              ],
            ),
            SwitchListTile.adaptive(
              value: filter.includeDrafts,
              onChanged: (value) =>
                  _apply(context, filter.copyWith(includeDrafts: value)),
              contentPadding: EdgeInsets.zero,
              dense: true,
              activeTrackColor: AppColors.mainAppColor,
              title: Text(
                'suppliers.show_drafts'.tr(),
                style: AppTextTheme.body2,
              ),
            ),
          ],
        );
      },
    );
  }
}
