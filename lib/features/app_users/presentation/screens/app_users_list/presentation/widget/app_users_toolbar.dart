import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/app_user_model.dart';
import '../logic/app_users_bloc.dart';

/// البحث (إيميل أو موبايل) وchips الأدوار.
class AppUsersToolbar extends StatefulWidget {
  const AppUsersToolbar({super.key});

  @override
  State<AppUsersToolbar> createState() => _AppUsersToolbarState();
}

class _AppUsersToolbarState extends State<AppUsersToolbar> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AppUsersBloc>();
    final horizontal = context.contentHorizontalPadding(16.w);

    return Padding(
      padding: EdgeInsetsDirectional.only(top: 8.h, bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontal),
            child: AppSearchBar(
              controller: _controller,
              hintText: 'app_users.search_hint'.tr(),
              onChanged: (v) => bloc.add(SearchAppUsersEvent(v)),
              onClear: () {
                _controller.clear();
                bloc.add(const SearchAppUsersEvent(''));
              },
            ),
          ),
          SizedBox(height: 10.h),
          BlocSelector<AppUsersBloc, AppUsersState, (List<AppRole>, String?)>(
            selector: (s) => (s.data?.roles ?? const [], s.data?.role),
            builder: (context, selected) {
              final (roles, role) = selected;
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: horizontal),
                child: Row(
                  spacing: 8.w,
                  children: [
                    _RoleChip(
                      label: 'app_users.filter_all'.tr(),
                      selected: role == null,
                      onTap: () =>
                          bloc.add(const FilterAppUsersByRoleEvent(null)),
                    ),
                    for (final r in roles)
                      _RoleChip(
                        label: r.nameAr,
                        selected: role == r.id,
                        onTap: () => bloc.add(FilterAppUsersByRoleEvent(r.id)),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _RoleChip extends StatelessWidget {
  const _RoleChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20.r),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: selected ? AppColors.mainAppColor : AppColors.bgSecondary,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: selected ? AppColors.mainAppColor : AppColors.border,
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          style: AppTextTheme.caption.copyWith(
            color: selected ? AppColors.whiteColor : AppColors.textSecondary,
            fontWeight: FontWeight.w600,
            fontSize: 12.sp,
          ),
        ),
      ),
    );
  }
}
