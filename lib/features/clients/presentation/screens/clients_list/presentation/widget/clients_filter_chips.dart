import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';

/// Chips الفلترة: "الكل" و"المتأخرين ({عدد})".
class ClientsFilterChips extends StatelessWidget {
  const ClientsFilterChips({
    super.key,
    required this.onlyOverdue,
    required this.overdueCount,
    required this.onChanged,
  });

  final bool onlyOverdue;

  /// إجمالي المتأخرين بغض النظر عن البحث — جاي من `overdueClientsCount`.
  final int overdueCount;

  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _Chip(
            label: 'clients.filter_all'.tr(),
            selected: !onlyOverdue,
            onTap: () => onChanged(false),
          ),
          SizedBox(width: 8.w),
          _Chip(
            label: 'clients.filter_overdue'
                .tr(namedArgs: {'count': '$overdueCount'}),
            selected: onlyOverdue,
            selectedColor: AppColors.error,
            onTap: () => onChanged(true),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.selectedColor,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? selectedColor;

  @override
  Widget build(BuildContext context) {
    final selectedColor = this.selectedColor ?? AppColors.mainAppColor;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20.r),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: selected ? selectedColor : AppColors.bgSecondary,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: selected ? selectedColor : AppColors.border,
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.caption.copyWith(
            color: selected ? Colors.white : AppColors.textSecondary,
            fontWeight: FontWeight.w600,
            fontSize: 12.sp,
          ),
        ),
      ),
    );
  }
}
