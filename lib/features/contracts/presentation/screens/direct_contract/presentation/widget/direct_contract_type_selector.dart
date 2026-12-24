import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';

/// "كاش" / "آجل" — segmented زي الداشبورد. مقفول في التعديل.
class DirectContractTypeSelector extends StatelessWidget {
  const DirectContractTypeSelector({
    super.key,
    required this.value,
    required this.onChanged,
    this.locked = false,
  });

  final PaymentType value;
  final ValueChanged<PaymentType> onChanged;
  final bool locked;

  /// ترتيب العرض: كاش ثم آجل.
  static const List<PaymentType> _order = [
    PaymentType.cash,
    PaymentType.deferred,
  ];

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: locked ? 0.75 : 1,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: AppColors.bgTertiary,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4.w,
          children: [
            for (final type in _order)
              _Segment(
                label: type.label,
                selected: type == value,
                onTap: locked ? null : () => onChanged(type),
              ),
          ],
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          constraints: BoxConstraints(minWidth: 84.w),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.mainAppColor : Colors.transparent,
            borderRadius: BorderRadius.circular(8.r),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.blackColor.withValues(alpha: 0.12),
                      blurRadius: 3,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: AppTextTheme.caption.copyWith(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
