import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/helpers/helpers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../models/lookup_models.dart';
import 'logic/contract_lookups_bloc.dart';
import 'lookup_picker_sheet.dart';

/// الصندوق اللي بيتداس عليه عشان يفتح اختيار (قايمة أو تاريخ)، بنفس شكل
/// حقول النص في الفورم، ومعاه عنوان فوق ورسالة خطأ تحت.
class PickerFieldBox extends StatelessWidget {
  const PickerFieldBox({
    super.key,
    required this.label,
    required this.value,
    required this.hint,
    required this.icon,
    required this.onTap,
    this.required = false,
    this.errorText,
    this.helperText,
    this.enabled = true,
    this.onClear,
  });

  /// نصوص مترجمة جاهزة.
  final String label;
  final String? value;
  final String hint;
  final IconData icon;
  final VoidCallback onTap;
  final bool required;
  final String? errorText;
  final String? helperText;
  final bool enabled;

  /// لو موجود وفيه قيمة، بيظهر زرار مسح مكان السهم.
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final hasError = errorText != null;
    final hasValue = value != null && value!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppFieldLabel(label: label, required: required),
        SizedBox(height: 6.h),
        Material(
          color: enabled ? AppColors.bgSecondary : AppColors.bgTertiary,
          borderRadius: BorderRadius.circular(12.r),
          child: InkWell(
            onTap: enabled ? onTap : null,
            borderRadius: BorderRadius.circular(12.r),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: hasError ? AppColors.error : AppColors.border,
                  width: hasError ? 1 : 0.5,
                ),
              ),
              child: Row(
                children: [
                  Icon(icon, size: 18.sp, color: AppColors.textHint),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Text(
                      hasValue ? value! : hint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.caption.copyWith(
                        color: hasValue
                            ? AppColors.textPrimary
                            : AppColors.textHint,
                      ),
                    ),
                  ),
                  if (enabled && onClear != null && hasValue)
                    InkResponse(
                      onTap: onClear,
                      radius: 16.r,
                      child: Icon(
                        Icons.close,
                        size: 18.sp,
                        color: AppColors.textHint,
                        semanticLabel: 'common.delete'.tr(),
                      ),
                    )
                  else if (enabled)
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 20.sp,
                      color: AppColors.textHint,
                    ),
                ],
              ),
            ),
          ),
        ),
        if (hasError) ...[
          SizedBox(height: 4.h),
          Text(
            errorText!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.text9.copyWith(color: AppColors.error),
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
      ],
    );
  }
}

/// اختيار من lookup (منتج، مخزن، خزنة، مندوب، مورد) جوه `Form`.
///
/// القايمة بتتقري من [ContractLookupsBloc] اللي فوق في الشجرة. الـ
/// `FormField` متعمله key بالقيمة المختارة، فلما الاختيار يتغيّر بيتبني
/// من جديد ورسالة الخطأ القديمة بتختفي.
class LookupPickerField extends StatelessWidget {
  const LookupPickerField({
    super.key,
    required this.label,
    required this.type,
    required this.selectedId,
    required this.onSelected,
    required this.icon,
    this.fallbackName,
    this.required = false,
    this.allowNone = false,
    this.helperText,
    this.validator,
    this.createLabel,
    this.onCreate,
  });

  /// مفتاح ترجمة.
  final String label;
  final LookupType type;
  final int? selectedId;

  /// `null` = المستخدم اختار "بدون" (لو [allowNone]).
  final ValueChanged<Lookup?> onSelected;
  final IconData icon;

  /// الاسم اللي بيتعرض لو القايمة لسه متحمّلتش (التعديل مثلاً).
  final String? fallbackName;
  final bool required;

  /// بيضيف اختيار "بدون" في أول القايمة.
  final bool allowNone;
  final String? helperText;

  /// تحقق إضافي بعد "مطلوب".
  final String? Function(int? id)? validator;

  /// عنصر "إضافة جديد" في آخر القايمة ([createLabel] مترجم جاهز).
  final String? createLabel;
  final VoidCallback? onCreate;

  @override
  Widget build(BuildContext context) {
    final name = context.select<ContractLookupsBloc, String?>(
      (bloc) => bloc.state.data?.nameOf(type, selectedId),
    );

    return FormField<int>(
      key: ValueKey('$type-$selectedId'),
      initialValue: selectedId,
      validator: (id) {
        if (required && id == null) return 'common.required_field'.tr();
        return validator?.call(id);
      },
      builder: (field) => PickerFieldBox(
        label: label.tr(),
        value: selectedId == null ? null : (name ?? fallbackName ?? '#$selectedId'),
        hint: 'contracts.choose'.tr(),
        icon: icon,
        required: required,
        errorText: field.errorText,
        helperText: helperText,
        onTap: () async {
          final picked = await LookupPickerSheet.show(
            context,
            title: label.tr(),
            type: type,
            selectedId: selectedId,
            allowNone: allowNone,
            createLabel: createLabel,
            onCreate: onCreate,
          );
          if (picked != null) onSelected(picked.value);
        },
      ),
    );
  }
}

/// اختيار تاريخ جوه `Form`.
class DatePickerField extends StatelessWidget {
  const DatePickerField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.required = false,
    this.firstDate,
    this.lastDate,
    this.helperText,
    this.validator,
  });

  /// مفتاح ترجمة.
  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onChanged;
  final bool required;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final String? helperText;
  final String? Function(DateTime? value)? validator;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final first = firstDate ?? DateTime(now.year - 5);
    final last = lastDate ?? DateTime(now.year + 10);
    var initial = value ?? now;
    if (initial.isBefore(first)) initial = first;
    if (initial.isAfter(last)) initial = last;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return FormField<DateTime>(
      key: ValueKey('$label-$value'),
      initialValue: value,
      validator: (date) {
        if (required && date == null) return 'common.required_field'.tr();
        return validator?.call(date);
      },
      builder: (field) => PickerFieldBox(
        label: label.tr(),
        value: value == null ? null : AppFormat.date(value),
        hint: 'contracts.choose_date'.tr(),
        icon: Icons.event_outlined,
        required: required,
        errorText: field.errorText,
        helperText: helperText,
        onTap: () => _pick(context),
      ),
    );
  }
}
