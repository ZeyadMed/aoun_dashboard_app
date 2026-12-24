import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../contracts/models/lookup_models.dart';
import '../../../../../../contracts/presentation/shared/lookup_picker_sheet.dart';
import '../logic/monthly_profits_bloc.dart';

/// فلاتر الـ AppBar: السنة، وللأدمن المندوب (الكل / الإدارة / مندوب).
class MonthlyProfitsFilterBar extends StatelessWidget
    implements PreferredSizeWidget {
  const MonthlyProfitsFilterBar({
    super.key,
    required this.canFilterRepresentative,
  });

  final bool canFilterRepresentative;

  /// عدد السنين المعروضة قبل السنة الحالية.
  static const int _yearsBack = 5;

  /// الارتفاع من مقاس الخط (`.sp`) عشان التابلت — شوف CLAUDE.md §3.1.
  static double get _controlHeight => 38.sp;

  @override
  Size get preferredSize => Size.fromHeight(_controlHeight + 12.h);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MonthlyProfitsBloc, MonthlyProfitsState>(
      buildWhen: (p, c) => p.metadata != c.metadata,
      builder: (context, state) {
        final bloc = context.read<MonthlyProfitsBloc>();
        return Padding(
          padding: EdgeInsetsDirectional.fromSTEB(16.w, 0, 16.w, 12.h),
          child: SizedBox(
            height: _controlHeight,
            child: Row(
              children: [
                Expanded(child: _YearDropdown(selected: bloc.year)),
                if (canFilterRepresentative) ...[
                  SizedBox(width: 8.w),
                  Expanded(
                    flex: 2,
                    child: _RepresentativeButton(
                      name: state.metadata['representativeName'] as String?,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  static List<int> get _years {
    final now = DateTime.now().year;
    return [for (var i = 0; i <= _yearsBack; i++) now - i];
  }
}

BoxDecoration _controlDecoration() => BoxDecoration(
  color: AppColors.bgSecondary,
  borderRadius: BorderRadius.circular(10.r),
  border: Border.all(color: AppColors.border),
);

class _YearDropdown extends StatelessWidget {
  const _YearDropdown({required this.selected});

  final int selected;

  @override
  Widget build(BuildContext context) {
    final years = MonthlyProfitsFilterBar._years;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      decoration: _controlDecoration(),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: years.contains(selected) ? selected : null,
          isExpanded: true,
          isDense: true,
          icon: Icon(Icons.keyboard_arrow_down_rounded, size: 20.sp),
          hint: Text('profits.year'.tr(), style: AppTextTheme.body2),
          style: AppTextTheme.body2.copyWith(color: AppColors.textPrimary),
          items: [
            for (final y in years)
              DropdownMenuItem(
                value: y,
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_month_outlined,
                      size: 16.sp,
                      color: AppColors.textHint,
                    ),
                    SizedBox(width: 6.w),
                    // السنة رقم من غير فواصل (`AppFormat.integer` بيكتبها 2,026).
                    Text('$y', maxLines: 1),
                  ],
                ),
              ),
          ],
          onChanged: (y) {
            if (y != null) {
              context.read<MonthlyProfitsBloc>().add(ChangeProfitsYearEvent(y));
            }
          },
        ),
      ),
    );
  }
}

class _RepresentativeButton extends StatelessWidget {
  const _RepresentativeButton({this.name});

  /// `null` = الكل.
  final String? name;

  Future<void> _pick(BuildContext context) async {
    final bloc = context.read<MonthlyProfitsBloc>();
    final picked = await LookupPickerSheet.show(
      context,
      title: 'profits.choose_representative'.tr(),
      type: LookupType.representatives,
      selectedId: bloc.representativeId,
      allowNone: true,
      noneLabel: 'treasury_common.all_representatives'.tr(),
    );
    if (picked == null) return;
    final value = picked.value;
    bloc.add(
      ChangeProfitsRepresentativeEvent(
        representativeId: value?.id,
        representativeName: value?.name,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final label = name ?? 'treasury_common.all_representatives'.tr();
    return InkWell(
      onTap: () => _pick(context),
      borderRadius: BorderRadius.circular(10.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        decoration: _controlDecoration(),
        child: Row(
          children: [
            Icon(Icons.badge_outlined, size: 16.sp, color: AppColors.textHint),
            SizedBox(width: 6.w),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.body2.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Icon(Icons.keyboard_arrow_down_rounded, size: 20.sp),
          ],
        ),
      ),
    );
  }
}
