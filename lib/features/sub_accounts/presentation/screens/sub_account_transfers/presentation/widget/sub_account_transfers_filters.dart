import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/sub_account_transfer_model.dart';
import '../../../../shared/sub_account_picker_sheet.dart';
import '../logic/sub_account_transfers_bloc.dart';

/// فوق الليستة: الفترة (DateRangePicker)، و"من حساب…"، و"إلى حساب…".
/// الـ Chip المختارة بتتمسح بالـ ✕.
class SubAccountTransfersFilters extends StatelessWidget {
  const SubAccountTransfersFilters({super.key});

  @override
  Widget build(BuildContext context) {
    final filter = context.select((SubAccountTransfersBloc b) => b.filter);
    final bloc = context.read<SubAccountTransfersBloc>();
    void apply(SubAccountTransfersFilter f) =>
        bloc.add(FilterSubAccountTransfersEvent(f));

    Future<void> pickPeriod() async {
      final now = DateTime.now();
      final from = filter.from;
      final to = filter.to;
      final range = await showDateRangePicker(
        context: context,
        firstDate: DateTime(now.year - 5),
        lastDate: DateTime(now.year + 1),
        initialDateRange: from != null && to != null
            ? DateTimeRange(start: from, end: to)
            : null,
      );
      if (range == null) return;
      apply(filter.copyWith(period: () => (range.start, range.end)));
    }

    Future<void> pickAccount({required bool from}) async {
      final picked = await SubAccountPickerSheet.show(
        context,
        title: (from ? 'sub_accounts.from_account' : 'sub_accounts.to_account')
            .tr(),
        selectedId: from ? filter.fromSubAccountId : filter.toSubAccountId,
      );
      if (picked == null) return;
      final value = (picked.id, picked.name);
      apply(
        from
            ? filter.copyWith(fromAccount: () => value)
            : filter.copyWith(toAccount: () => value),
      );
    }

    final padding = context.contentHorizontalPadding(16.w);
    final fromName = filter.fromSubAccountName;
    final toName = filter.toSubAccountName;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsetsDirectional.fromSTEB(padding, 8.h, padding, 10.h),
      child: Row(
        spacing: 8.w,
        children: [
          _FilterChip(
            icon: Icons.date_range_outlined,
            label: filter.hasPeriod
                ? '${AppFormat.date(filter.from)} - ${AppFormat.date(filter.to)}'
                : 'sub_accounts.period_chip'.tr(),
            active: filter.hasPeriod,
            onTap: pickPeriod,
            onClear: () => apply(filter.copyWith(period: () => null)),
          ),
          _FilterChip(
            icon: Icons.call_made_rounded,
            label: filter.fromSubAccountId == null
                ? 'sub_accounts.from_account_chip'.tr()
                : 'sub_accounts.from_named'.tr(
                    namedArgs: {'name': fromName ?? ''},
                  ),
            active: filter.fromSubAccountId != null,
            onTap: () => pickAccount(from: true),
            onClear: () => apply(filter.copyWith(fromAccount: () => null)),
          ),
          _FilterChip(
            icon: Icons.call_received_rounded,
            label: filter.toSubAccountId == null
                ? 'sub_accounts.to_account_chip'.tr()
                : 'sub_accounts.to_named'.tr(namedArgs: {'name': toName ?? ''}),
            active: filter.toSubAccountId != null,
            onTap: () => pickAccount(from: false),
            onClear: () => apply(filter.copyWith(toAccount: () => null)),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
    required this.onClear,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.mainAppColor : AppColors.textSecondary;
    return InputChip(
      selected: active,
      showCheckmark: false,
      selectedColor: AppColors.mainLight,
      avatar: Icon(icon, size: 16.sp, color: color),
      label: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 170.w),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.caption.copyWith(
            color: active ? AppColors.mainAppColor : AppColors.textPrimary,
            fontWeight: active ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
      onPressed: onTap,
      onDeleted: active ? onClear : null,
      deleteIcon: Icon(Icons.close_rounded, size: 16.sp, color: color),
    );
  }
}
