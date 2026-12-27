import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/helpers/helpers.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../../../core/widgets/widgets.dart';

/// عنوان الحقل + الحقل + رسالة الخطأ تحته — نفس شكل حقول الداشبورد.
class DirectFieldShell extends StatelessWidget {
  const DirectFieldShell({
    super.key,
    required this.label,
    required this.child,
    this.required = false,
    this.note,
    this.trailing,
    this.errorText,
    this.helperText,
  });

  /// نصوص مترجمة جاهزة.
  final String label;
  final Widget child;
  final bool required;

  /// "(اختياري)" مثلاً.
  final String? note;

  /// جنب العنوان (badge "تلقائي/مخصص" مثلاً).
  final Widget? trailing;
  final String? errorText;
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    final error = errorText;
    final helper = helperText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Flexible(
              child: AppFieldLabel(
                label: label,
                required: required,
                note: note,
              ),
            ),
            if (trailing != null) ...[SizedBox(width: 6.w), trailing!],
          ],
        ),
        SizedBox(height: 6.h),
        child,
        if (error != null) ...[
          SizedBox(height: 4.h),
          Text(
            error,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption.copyWith(
              color: AppColors.error,
              fontSize: 11.sp,
            ),
          ),
        ] else if (helper != null) ...[
          SizedBox(height: 4.h),
          Text(
            helper,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption.copyWith(
              color: AppColors.textHint,
              fontSize: 11.sp,
            ),
          ),
        ],
      ],
    );
  }
}

/// حقل نص. الـ validation من الـ controller ([errorText])، والحقل
/// الـ read-only خلفيته رمادي ونصه بلون الـ primary.
class DirectTextField extends StatelessWidget {
  const DirectTextField({
    super.key,
    required this.label,
    required this.controller,
    this.required = false,
    this.note,
    this.trailing,
    this.hint,
    this.readOnly = false,
    this.enabled = true,
    this.suffixText,
    this.errorText,
    this.helperText,
    this.keyboardType,
    this.inputFormatters,
    this.ltr = false,
    this.maxLines = 1,
    this.maxLength,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final bool required;
  final String? note;
  final Widget? trailing;

  /// placeholder مترجم جاهز.
  final String? hint;
  final bool readOnly;
  final bool enabled;
  final String? suffixText;
  final String? errorText;
  final String? helperText;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  /// الأرقام والمبالغ بتتكتب LTR.
  final bool ltr;
  final int maxLines;
  final int? maxLength;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return DirectFieldShell(
      label: label,
      required: required,
      note: note,
      trailing: trailing,
      errorText: errorText,
      helperText: helperText,
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        enabled: enabled,
        keyboardType: keyboardType,
        inputFormatters: [
          ...?inputFormatters,
          if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
        ],
        maxLines: maxLines,
        minLines: 1,
        onChanged: onChanged,
        textDirection: ltr ? TextDirection.ltr : null,
        style: AppTextTheme.caption.copyWith(
          fontSize: 13.sp,
          color: readOnly ? AppColors.mainAppColor : AppColors.textPrimary,
          fontWeight: readOnly ? FontWeight.w600 : FontWeight.w400,
        ),
        decoration: directInputDecoration(
          hint: hint,
          hasError: errorText != null,
          filled: readOnly || !enabled,
          suffixText: suffixText,
        ),
      ),
    );
  }
}

/// نفس شكل [DirectTextField] لأي حقل تاني.
InputDecoration directInputDecoration({
  String? hint,
  bool hasError = false,
  bool filled = false,
  String? suffixText,
}) {
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(8.r),
        borderSide: BorderSide(color: color, width: width),
      );

  final base = hasError ? AppColors.error : AppColors.border;
  return InputDecoration(
    hintText: hint,
    hintStyle: AppTextTheme.caption.copyWith(
      fontSize: 13.sp,
      color: AppColors.textHint,
    ),
    suffixText: suffixText,
    suffixStyle: AppTextTheme.caption.copyWith(color: AppColors.textHint),
    isDense: true,
    filled: true,
    fillColor: filled ? AppColors.bgTertiary : AppColors.bgSecondary,
    contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
    border: border(base),
    enabledBorder: border(base),
    disabledBorder: border(AppColors.border),
    focusedBorder: border(hasError ? AppColors.error : AppColors.mainAppColor),
  );
}

/// صندوق بيتداس عليه يفتح اختيار (قايمة أو تاريخ).
class DirectSelectBox extends StatelessWidget {
  const DirectSelectBox({
    super.key,
    required this.value,
    required this.placeholder,
    required this.onTap,
    this.enabled = true,
    this.hasError = false,
    this.icon = Icons.keyboard_arrow_down_rounded,
    this.ltr = false,
  });

  final String? value;
  final String placeholder;
  final VoidCallback onTap;
  final bool enabled;
  final bool hasError;
  final IconData icon;
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    final hasValue = value != null && value!.isNotEmpty;

    return Opacity(
      opacity: enabled ? 1 : 0.75,
      child: Material(
        color: enabled ? AppColors.bgSecondary : AppColors.bgTertiary,
        borderRadius: BorderRadius.circular(8.r),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(8.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: hasError ? AppColors.error : AppColors.border,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    hasValue ? value! : placeholder,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textDirection: ltr && hasValue ? TextDirection.ltr : null,
                    textAlign: TextAlign.start,
                    style: AppTextTheme.caption.copyWith(
                      fontSize: 13.sp,
                      color: hasValue
                          ? AppColors.textPrimary
                          : AppColors.textHint,
                    ),
                  ),
                ),
                SizedBox(width: 6.w),
                Icon(icon, size: 18.sp, color: AppColors.textHint),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// اختيار تاريخ — التاريخ بيتعرض LTR.
class DirectDateField extends StatelessWidget {
  const DirectDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.formatted,
    this.required = false,
    this.errorText,
  });

  final String label;
  final DateTime? value;

  /// التاريخ متنسّق (`AppFormat.date`).
  final String? formatted;
  final ValueChanged<DateTime> onChanged;
  final bool required;
  final String? errorText;

  Future<void> _pick(BuildContext context) async {
    final now = DateTime.now();
    final first = DateTime(now.year - 10);
    final last = DateTime(now.year + 15);
    var initial = value ?? now;
    if (initial.isBefore(first)) initial = first;
    if (initial.isAfter(last)) initial = last;

    final picked = await AppDatePicker.pickDate(
      context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    return DirectFieldShell(
      label: label,
      required: required,
      errorText: errorText,
      child: DirectSelectBox(
        value: formatted,
        placeholder: '',
        icon: Icons.event_outlined,
        ltr: true,
        hasError: errorText != null,
        onTap: () => _pick(context),
      ),
    );
  }
}

/// قيمة read-only في شكل حقل (خلفية رمادي، نص primary bold).
class DirectReadOnlyField extends StatelessWidget {
  const DirectReadOnlyField({
    super.key,
    required this.label,
    required this.value,
    this.required = false,
    this.trailing,
    this.placeholder,
    this.ltr = false,
    this.centered = false,
    this.color,
  });

  final String label;
  final String value;
  final bool required;
  final Widget? trailing;

  /// لو [value] فاضي.
  final String? placeholder;
  final bool ltr;
  final bool centered;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final empty = value.trim().isEmpty;

    return DirectFieldShell(
      label: label,
      required: required,
      trailing: trailing,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: AppColors.bgTertiary,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          empty ? (placeholder ?? '') : value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: centered ? TextAlign.center : TextAlign.start,
          textDirection: ltr && !empty ? TextDirection.ltr : null,
          style: AppTextTheme.caption.copyWith(
            fontSize: 13.sp,
            color: empty
                ? AppColors.textHint
                : (color ?? AppColors.mainAppColor),
            fontWeight: empty ? FontWeight.w400 : FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
