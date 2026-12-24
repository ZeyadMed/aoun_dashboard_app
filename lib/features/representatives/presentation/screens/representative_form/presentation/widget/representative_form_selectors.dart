import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/representative_model.dart';
import '../../../../shared/representative_badges.dart';
import 'representative_form_controller.dart';

/// الاختيارات اللي مش نص: الصلاحيات والحالة (SegmentedButton)، ونسبة
/// العمولة (Slider)، والتقييم (نجوم).
class RepresentativeFormSelectors extends StatelessWidget {
  const RepresentativeFormSelectors({super.key, required this.controller});

  final RepresentativeFormController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final c = controller;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14.h,
          children: [
            _Labeled(
              label: 'representatives.permissions'.tr(),
              required: true,
              helper: 'representatives.permissions_hint'.tr(),
              child: _Segmented<RepresentativePermission>(
                values: RepresentativePermission.values,
                selected: c.permissions,
                labelOf: (p) => p.label,
                onChanged: (p) => c.permissions = p,
              ),
            ),
            _Labeled(
              label: 'representatives.status_label'.tr(),
              child: _Segmented<RepresentativeStatus>(
                values: RepresentativeStatus.values,
                selected: c.status,
                labelOf: (s) => s.label,
                onChanged: (s) => c.status = s,
              ),
            ),
            _Labeled(
              label: 'representatives.commission_rate'.tr(),
              helper: 'representatives.commission_rate_hint'.tr(),
              trailing: Text(
                AppFormat.percent(c.rate),
                style: AppTextTheme.body2.copyWith(
                  color: AppColors.mainAppColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              child: Slider(
                value: c.rate,
                max: 100,
                divisions: 200,
                label: AppFormat.percent(c.rate),
                activeColor: AppColors.mainAppColor,
                onChanged: (v) => c.rate = v,
              ),
            ),
            _Labeled(
              label: 'representatives.rating'.tr(),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: RatingInput(
                  value: c.rating,
                  onChanged: (v) => c.rating = v,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Labeled extends StatelessWidget {
  const _Labeled({
    required this.label,
    required this.child,
    this.helper,
    this.trailing,
    this.required = false,
  });

  final String label;
  final Widget child;
  final String? helper;
  final Widget? trailing;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: AppFieldLabel(label: label, required: required)),
            ?trailing,
          ],
        ),
        SizedBox(height: 6.h),
        child,
        if (helper != null)
          Text(
            helper!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
          ),
      ],
    );
  }
}

/// SegmentedButton بعرض الحقل كله، والنص بيصغر في سطرين على الشاشات
/// الصغيرة بدل ما يعمل overflow.
class _Segmented<T extends Object> extends StatelessWidget {
  const _Segmented({
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
  });

  final List<T> values;
  final T selected;
  final String Function(T value) labelOf;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<T>(
      expandedInsets: EdgeInsets.zero,
      showSelectedIcon: false,
      selected: {selected},
      onSelectionChanged: (set) => onChanged(set.first),
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: AppColors.mainLight,
        selectedForegroundColor: AppColors.mainAppColor,
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 6.h),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
      ),
      segments: [
        for (final v in values)
          ButtonSegment<T>(
            value: v,
            label: Text(
              labelOf(v),
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
            ),
          ),
      ],
    );
  }
}
