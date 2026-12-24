import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/enum/status.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../models/shareholder_model.dart';
import 'logic/capital_treasuries_bloc.dart';

/// اختيار خزنة من `shareholders/treasuries-lookup` (من غير خزن الأرباح).
/// خزنة المندوب مكتوب تحتها "خزنة مندوب: …".
///
/// محتاج [CapitalTreasuriesBloc] فوق في الشجرة.
class CapitalTreasuryField extends StatelessWidget {
  const CapitalTreasuryField({
    super.key,
    required this.selectedId,
    required this.onChanged,
    this.label = 'shareholders.treasury',
    this.required = true,
    this.helperText,
  });

  /// مفتاح ترجمة.
  final String label;
  final int? selectedId;
  final ValueChanged<int?> onChanged;
  final bool required;

  /// نص مترجم جاهز.
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CapitalTreasuriesBloc, CapitalTreasuriesState>(
      builder: (context, state) {
        final treasuries = state.data ?? const <CapitalTreasury>[];
        CapitalTreasury? selected;
        for (final t in treasuries) {
          if (t.id == selectedId) selected = t;
        }
        final repName = selected?.representativeName;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppFieldLabel(label: label.tr(), required: required),
            SizedBox(height: 6.h),
            DropdownButtonFormField<int>(
              // بيتبني من جديد لما القايمة توصل عشان القيمة المختارة تظهر.
              key: ValueKey('capital-treasury-${treasuries.length}'),
              initialValue: selected?.id,
              isExpanded: true,
              validator: (id) =>
                  required && id == null ? 'common.required_field'.tr() : null,
              onChanged: onChanged,
              hint: Text(
                state.status == Status.loading
                    ? 'common.loading'.tr()
                    : 'shareholders.choose_treasury'.tr(),
                style: AppTextTheme.caption,
              ),
              selectedItemBuilder: (_) => [
                for (final t in treasuries)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      t.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.body2,
                    ),
                  ),
              ],
              decoration: InputDecoration(
                prefixIcon: Icon(
                  Icons.account_balance_outlined,
                  size: 18.sp,
                  color: AppColors.textHint,
                ),
                filled: true,
                fillColor: AppColors.bgSecondary,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12.w,
                  vertical: 12.h,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
              items: [
                for (final t in treasuries)
                  DropdownMenuItem(
                    value: t.id,
                    child: _Option(treasury: t),
                  ),
              ],
            ),
            if (repName != null) ...[
              SizedBox(height: 4.h),
              Text(
                'shareholders.rep_treasury'.tr(namedArgs: {'name': repName}),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.caption.copyWith(
                  fontSize: 11.sp,
                  color: AppColors.mainAppColor,
                ),
              ),
            ] else if (helperText != null) ...[
              SizedBox(height: 4.h),
              Text(
                helperText!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
              ),
            ],
            if (state.status == Status.failure && treasuries.isEmpty)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => context.read<CapitalTreasuriesBloc>().add(
                    const LoadCapitalTreasuriesEvent(),
                  ),
                  icon: Icon(Icons.refresh, size: 16.sp),
                  label: Text('common.retry'.tr(), style: AppTextTheme.caption),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({required this.treasury});

  final CapitalTreasury treasury;

  @override
  Widget build(BuildContext context) {
    final rep = treasury.representativeName;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          treasury.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.body2,
        ),
        if (rep != null)
          Text(
            'shareholders.rep_treasury'.tr(namedArgs: {'name': rep}),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
          ),
      ],
    );
  }
}
