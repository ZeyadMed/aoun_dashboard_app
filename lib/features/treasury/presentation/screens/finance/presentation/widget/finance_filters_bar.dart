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
import '../../../../../models/finance_entry_model.dart';
import '../../../../shared/logic/treasuries_bloc.dart';
import '../logic/finance_list_bloc.dart';
import 'finance_option_sheet.dart';
import 'finance_representative_options.dart';

/// Chips الفلاتر: الخزنة، والمندوب (للأدمن بس، ومعاه "الإدارة")، والفترة،
/// و"مسح الفلاتر" لو فيه فلتر شغّال.
class FinanceFiltersBar extends StatelessWidget {
  const FinanceFiltersBar({super.key, required this.kind});

  final FinanceKind kind;

  @override
  Widget build(BuildContext context) {
    final showRepresentative =
        getIt<PermissionsService>().canAssignFinanceRepresentative;

    return BlocBuilder<FinanceListBloc, FinanceListState>(
      buildWhen: (p, c) => p.metadata['filter'] != c.metadata['filter'],
      builder: (context, _) {
        final filter = context.read<FinanceListBloc>().filter;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            spacing: 8.w,
            children: [
              _TreasuryChip(filter: filter),
              if (showRepresentative) _RepresentativeChip(filter: filter),
              _PeriodChip(filter: filter),
              if (!filter.isEmpty)
                ActionChip(
                  avatar: Icon(
                    Icons.filter_alt_off_outlined,
                    size: 16.sp,
                    color: AppColors.error,
                  ),
                  label: Text(
                    'treasury_common.clear_filters'.tr(),
                    style: AppTextTheme.caption.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                  onPressed: () => _apply(context, const FinanceFilter()),
                ),
            ],
          ),
        );
      },
    );
  }
}

void _apply(BuildContext context, FinanceFilter filter) =>
    context.read<FinanceListBloc>().add(ChangeFinanceFilterEvent(filter));

class _TreasuryChip extends StatelessWidget {
  const _TreasuryChip({required this.filter});

  final FinanceFilter filter;

  Future<void> _pick(BuildContext context) async {
    final treasuries = context.read<TreasuriesBloc>();
    final option = await FinanceOptionSheet.show(
      context,
      title: 'treasury_common.treasury'.tr(),
      selectedId: filter.treasuryId,
      loading:
          treasuries.state.status == Status.loading && treasuries.all.isEmpty,
      options: [
        FinanceOption(null, 'treasury_common.all_treasuries'.tr()),
        for (final t in treasuries.all) FinanceOption(t.id, t.name),
      ],
    );
    if (option == null || !context.mounted) return;
    _apply(context, filter.copyWith(treasuryId: () => option.id));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TreasuriesBloc, TreasuriesState>(
      builder: (context, _) {
        final name = context
            .read<TreasuriesBloc>()
            .byId(filter.treasuryId)
            ?.name;
        return _FilterChip(
          icon: Icons.account_balance_outlined,
          active: filter.treasuryId != null,
          label: filter.treasuryId == null
              ? 'treasury_common.all_treasuries'.tr()
              : name ?? 'treasury_common.treasury'.tr(),
          onTap: () => _pick(context),
        );
      },
    );
  }
}

class _RepresentativeChip extends StatelessWidget {
  const _RepresentativeChip({required this.filter});

  final FinanceFilter filter;

  Future<void> _pick(BuildContext context) async {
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
    return BlocBuilder<ContractLookupsBloc, ContractLookupsState>(
      builder: (context, state) {
        final id = filter.representativeId;
        return _FilterChip(
          icon: Icons.badge_outlined,
          active: id != null,
          label: id == null
              ? 'treasury_common.all_representatives'.tr()
              : financeRepresentativeName(state.data, id),
          onTap: () => _pick(context),
        );
      },
    );
  }
}

class _PeriodChip extends StatelessWidget {
  const _PeriodChip({required this.filter});

  final FinanceFilter filter;

  Future<void> _pick(BuildContext context) async {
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

  @override
  Widget build(BuildContext context) {
    final from = filter.from;
    final to = filter.to;
    final active = from != null || to != null;
    return _FilterChip(
      icon: Icons.date_range_outlined,
      active: active,
      label: active
          ? '${AppFormat.date(from)} - ${AppFormat.date(to)}'
          : 'treasury_common.period'.tr(),
      onTap: () => _pick(context),
    );
  }
}

/// Chip فلتر — ملوّنة لو الفلتر شغّال.
class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.mainAppColor : AppColors.textSecondary;
    return FilterChip(
      selected: active,
      showCheckmark: false,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.mainLight,
      backgroundColor: AppColors.bgSecondary,
      side: BorderSide(
        color: active ? AppColors.mainAppColor : AppColors.border,
      ),
      avatar: Icon(icon, size: 16.sp, color: color),
      label: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 160.w),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.caption.copyWith(
                  color: color,
                  fontWeight: active ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
            SizedBox(width: 2.w),
            Icon(Icons.keyboard_arrow_down_rounded, size: 16.sp, color: color),
          ],
        ),
      ),
    );
  }
}
