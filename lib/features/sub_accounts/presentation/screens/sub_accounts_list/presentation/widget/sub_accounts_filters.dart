import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../contracts/models/lookup_models.dart';
import '../../../../../../contracts/presentation/shared/lookup_picker_sheet.dart';
import '../../../../../models/sub_account_model.dart';
import '../logic/sub_accounts_list_bloc.dart';

/// تحت البحث: Chips المالك (الكل / الإدارة / مندوب…) — مخفية للمندوب —
/// وزرار الترتيب.
class SubAccountsFilters extends StatelessWidget {
  const SubAccountsFilters({super.key});

  Future<void> _pickRepresentative(
    BuildContext context,
    SubAccountsFilter filter,
  ) async {
    final bloc = context.read<SubAccountsListBloc>();
    final picked = await LookupPickerSheet.show(
      context,
      title: 'sub_accounts.choose_representative'.tr(),
      type: LookupType.representatives,
      selectedId: filter.isRepresentative ? filter.representativeId : null,
    );
    final rep = picked?.value;
    if (rep == null) return;
    bloc.add(FilterSubAccountsEvent(filter.withOwner(rep.id, name: rep.name)));
  }

  @override
  Widget build(BuildContext context) {
    final canFilterOwner = getIt<PermissionsService>().canAssignSubAccountOwner;
    final filter = context.select((SubAccountsListBloc b) => b.filter);
    final bloc = context.read<SubAccountsListBloc>();

    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: context.contentHorizontalPadding(16.w),
        end: context.contentHorizontalPadding(16.w) - 8.w,
        bottom: 8.h,
      ),
      child: Row(
        children: [
          Expanded(
            child: canFilterOwner
                ? SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      spacing: 8.w,
                      children: [
                        _OwnerChip(
                          label: 'sub_accounts.filter_all'.tr(),
                          selected: filter.representativeId == null,
                          onTap: () => bloc.add(
                            FilterSubAccountsEvent(filter.withOwner(null)),
                          ),
                        ),
                        _OwnerChip(
                          label: 'sub_accounts.filter_management'.tr(),
                          selected: filter.isManagement,
                          onTap: () => bloc.add(
                            FilterSubAccountsEvent(
                              filter.withOwner(SubAccountsFilter.managementId),
                            ),
                          ),
                        ),
                        _OwnerChip(
                          label: filter.isRepresentative
                              ? (filter.representativeName ?? '')
                              : 'sub_accounts.filter_representative'.tr(),
                          icon: Icons.badge_outlined,
                          selected: filter.isRepresentative,
                          onTap: () => _pickRepresentative(context, filter),
                        ),
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          _SortButton(
            value: filter.sort,
            onSelected: (sort) =>
                bloc.add(FilterSubAccountsEvent(filter.withSort(sort))),
          ),
        ],
      ),
    );
  }
}

class _OwnerChip extends StatelessWidget {
  const _OwnerChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final icon = this.icon;
    return ChoiceChip(
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => onTap(),
      avatar: icon == null
          ? null
          : Icon(
              icon,
              size: 16.sp,
              color: selected ? AppColors.mainAppColor : AppColors.textHint,
            ),
      selectedColor: AppColors.mainLight,
      label: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 140.w),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.caption.copyWith(
            color: selected ? AppColors.mainAppColor : AppColors.textPrimary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

/// الأحدث / الأعلى رصيداً / الأقل رصيداً / الاسم أ-ي / الاسم ي-أ.
class _SortButton extends StatelessWidget {
  const _SortButton({required this.value, required this.onSelected});

  final SubAccountSort value;
  final ValueChanged<SubAccountSort> onSelected;

  @override
  Widget build(BuildContext context) {
    final active = value != SubAccountSort.newest;
    return PopupMenuButton<SubAccountSort>(
      tooltip: 'sub_accounts.sort'.tr(),
      initialValue: value,
      onSelected: onSelected,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      icon: Icon(
        Icons.sort_rounded,
        size: 24.sp,
        color: active ? AppColors.mainAppColor : AppColors.textSecondary,
      ),
      itemBuilder: (_) => [
        for (final sort in SubAccountSort.values)
          PopupMenuItem(
            value: sort,
            child: Row(
              children: [
                Icon(
                  sort == value
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  size: 18.sp,
                  color: sort == value
                      ? AppColors.mainAppColor
                      : AppColors.textHint,
                ),
                SizedBox(width: 8.w),
                Text(sort.label, style: AppTextTheme.body2),
              ],
            ),
          ),
      ],
    );
  }
}
