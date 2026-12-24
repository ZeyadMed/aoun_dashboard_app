import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import 'direct_contract_controller.dart';

/// 4 خانات متساوية. الخطوة الحالية بلون الـ primary، واللي قبلها أخضر
/// بـ ✓. على الموبايل الأرقام بس (زي الداشبورد على الشاشات الصغيرة).
class DirectContractStepper extends StatelessWidget {
  const DirectContractStepper({
    super.key,
    required this.current,
    required this.maxReached,
    required this.enabled,
    required this.onTap,
  });

  final int current;
  final int maxReached;

  /// `false` أثناء الحفظ.
  final bool enabled;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final showLabels = context.isTablet;
    const steps = DirectContractStep.values;

    return Row(
      spacing: 6.w,
      children: [
        for (var i = 0; i < steps.length; i++)
          Expanded(
            child: _StepChip(
              number: i + 1,
              title: showLabels ? steps[i].title : null,
              active: i == current,
              done: i < current,
              onTap: enabled && i <= maxReached && i != current
                  ? () => onTap(i)
                  : null,
            ),
          ),
      ],
    );
  }
}

class _StepChip extends StatelessWidget {
  const _StepChip({
    required this.number,
    required this.title,
    required this.active,
    required this.done,
    required this.onTap,
  });

  final int number;
  final String? title;
  final bool active;
  final bool done;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textColor = active
        ? Colors.white
        : (done ? AppColors.success : AppColors.textHint);
    final style = AppTextTheme.caption.copyWith(
      color: textColor,
      fontWeight: FontWeight.w600,
    );
    final title = this.title;

    return Semantics(
      button: onTap != null,
      selected: active,
      child: Material(
        color: active ? AppColors.mainAppColor : AppColors.bgTertiary,
        borderRadius: BorderRadius.circular(10.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10.r),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 22.sp,
                  height: 22.sp,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: active ? 0.25 : 0.6),
                  ),
                  child: Text(done ? '✓' : '$number', style: style),
                ),
                if (title != null) ...[
                  SizedBox(width: 6.w),
                  Flexible(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: style,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
