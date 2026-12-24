import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../shared/logic/treasuries_bloc.dart';

/// صف Chips أفقي: "الكل" + كل خزنة مسموحة. لو فيه خزنة واحدة بس
/// (مندوب غالباً) الصف مبيظهرش.
class OperationsTreasuryChips extends StatelessWidget {
  const OperationsTreasuryChips({
    super.key,
    required this.selectedId,
    required this.onSelected,
  });

  /// `null` = الكل.
  final int? selectedId;
  final ValueChanged<int?> onSelected;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TreasuriesBloc, TreasuriesState>(
      builder: (context, state) {
        final treasuries = context.read<TreasuriesBloc>().selectable;
        if (treasuries.length < 2) return const SizedBox.shrink();

        final horizontal = context.contentHorizontalPadding(16.w);
        // من غير ارتفاع ثابت — الارتفاع من مقاس الخط (بيكبر على التابلت).
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsetsDirectional.fromSTEB(
            horizontal,
            8.h,
            horizontal,
            8.h,
          ),
          child: Row(
            spacing: 8.w,
            children: [
              _TreasuryChip(
                label: 'common.all'.tr(),
                selected: selectedId == null,
                onTap: () => onSelected(null),
              ),
              for (final t in treasuries)
                _TreasuryChip(
                  label: t.name,
                  selected: t.id == selectedId,
                  onTap: () => onSelected(t.id),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _TreasuryChip extends StatelessWidget {
  const _TreasuryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 160.w),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.caption.copyWith(
            color: selected ? AppColors.mainAppColor : AppColors.textSecondary,
            fontWeight: selected ? FontWeight.w600 : null,
          ),
        ),
      ),
      selected: selected,
      showCheckmark: false,
      selectedColor: AppColors.mainLight,
      backgroundColor: AppColors.bgSecondary,
      side: BorderSide(
        color: selected ? AppColors.mainAppColor : AppColors.border,
      ),
      visualDensity: VisualDensity.compact,
      onSelected: (_) => onTap(),
    );
  }
}
