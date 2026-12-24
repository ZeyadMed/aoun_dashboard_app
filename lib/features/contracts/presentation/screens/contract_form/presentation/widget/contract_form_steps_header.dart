import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/constant/app_breakpoints.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import 'contract_form_step.dart';

/// دواير الخطوات فوق الفورم. الضغط على خطوة بيروح لها (والـ stepper
/// بيتأكد من الخطوات اللي قبلها الأول).
class ContractFormStepsHeader extends StatelessWidget {
  const ContractFormStepsHeader({
    super.key,
    required this.steps,
    required this.current,
    required this.onTap,
  });

  final List<ContractFormStep> steps;
  final int current;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 10.h),
      decoration: const BoxDecoration(
        color: AppColors.bgSecondary,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: context.isTablet
                ? AppBreakpoints.maxContentWidth
                : double.infinity,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < steps.length; i++)
                Expanded(
                  child: _StepDot(
                    number: i + 1,
                    title: steps[i].title,
                    active: i == current,
                    done: i < current,
                    // الخط اللي قبل الخطوة بيتلوّن لما نوصلها.
                    lineBefore: i == 0 ? null : i <= current,
                    lineAfter: i == steps.length - 1 ? null : i < current,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({
    required this.number,
    required this.title,
    required this.active,
    required this.done,
    required this.lineBefore,
    required this.lineAfter,
    required this.onTap,
  });

  final int number;
  final String title;
  final bool active;
  final bool done;

  /// `null` = مفيش خط (أول أو آخر خطوة)، و`true` = متلوّن.
  final bool? lineBefore;
  final bool? lineAfter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final highlighted = active || done;

    return Semantics(
      button: true,
      selected: active,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8.r),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: _Line(state: lineBefore)),
                Container(
                  width: 28.r,
                  height: 28.r,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: highlighted
                        ? AppColors.mainAppColor
                        : AppColors.bgTertiary,
                    border: active
                        ? Border.all(color: AppColors.mainLight, width: 3)
                        : null,
                  ),
                  child: done
                      ? Icon(Icons.check, size: 16.sp, color: Colors.white)
                      : Text(
                          '$number',
                          style: AppTextTheme.caption.copyWith(
                            fontWeight: FontWeight.bold,
                            color: highlighted
                                ? Colors.white
                                : AppColors.textSecondary,
                          ),
                        ),
                ),
                Expanded(child: _Line(state: lineAfter)),
              ],
            ),
            SizedBox(height: 4.h),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppTextTheme.text9.copyWith(
                color: active
                    ? AppColors.mainAppColor
                    : AppColors.textSecondary,
                fontWeight: active ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.state});

  final bool? state;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 2.h,
      color: switch (state) {
        null => Colors.transparent,
        true => AppColors.mainAppColor,
        false => AppColors.border,
      },
    );
  }
}
