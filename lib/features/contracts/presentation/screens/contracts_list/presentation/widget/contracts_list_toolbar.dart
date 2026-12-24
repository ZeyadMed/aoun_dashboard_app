import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../data/contracts_list_model_request.dart';
import '../logic/contracts_list_bloc.dart';
import 'contracts_active_filters.dart';
import 'contracts_filter_sheet.dart';

/// الجزء الثابت فوق الليستة: البحث وزرار الفلاتر والفلاتر المختارة.
class ContractsListToolbar extends StatelessWidget {
  const ContractsListToolbar({super.key, required this.searchController});

  final TextEditingController searchController;

  Future<void> _openFilters(BuildContext context) async {
    final bloc = context.read<ContractsListBloc>();
    final filter = await ContractsFilterSheet.show(context, initial: bloc.filter);
    if (filter != null) bloc.add(ApplyContractsFilterEvent(filter));
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<ContractsListBloc>();

    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: context.contentHorizontalPadding(16.w),
        end: context.contentHorizontalPadding(16.w),
        top: 8.h,
        bottom: 8.h,
      ),
      // بيتبني من جديد بس لما الفلاتر تتغيّر.
      child: BlocSelector<ContractsListBloc, ContractsListState,
          ContractsFilter>(
        selector: (_) => bloc.filter,
        builder: (context, filter) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: AppSearchBar(
                    controller: searchController,
                    hintText: 'contracts.search_hint'.tr(),
                    onChanged: (value) => bloc.add(SearchContractsEvent(value)),
                    onClear: () {
                      searchController.clear();
                      bloc.add(const SearchContractsEvent(''));
                    },
                  ),
                ),
                SizedBox(width: 8.w),
                _FilterButton(
                  count: filter.activeCount,
                  onTap: () => _openFilters(context),
                ),
              ],
            ),
            if (!filter.isEmpty) ...[
              SizedBox(height: 8.h),
              ContractsActiveFilters(
                filter: filter,
                onChanged: (next) => bloc.add(ApplyContractsFilterEvent(next)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// زرار الفلاتر وعليه عدد الفلاتر المفعّلة.
class _FilterButton extends StatelessWidget {
  const _FilterButton({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final active = count > 0;

    return Badge(
      isLabelVisible: active,
      label: Text('$count'),
      backgroundColor: AppColors.mainAppColor,
      child: Material(
        color: active ? AppColors.mainLight : AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(12.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12.r),
          child: Container(
            width: 48.r,
            height: 48.r,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: active ? AppColors.mainAppColor : AppColors.border,
              ),
            ),
            child: Icon(
              Icons.tune,
              size: 22.sp,
              color: active ? AppColors.mainAppColor : AppColors.textSecondary,
              semanticLabel: 'contracts.filters'.tr(),
            ),
          ),
        ),
      ),
    );
  }
}
