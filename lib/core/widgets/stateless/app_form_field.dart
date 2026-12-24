part of '../widgets.dart';

/// حقل في فورم: عنوان فوق (مع * للمطلوب) و`CustomTextFormField`.
///
/// فورماترات الأرقام الجاهزة في `AppInputFormatters` (core/helpers).
class AppFormField extends StatelessWidget {
  const AppFormField({
    super.key,
    required this.label,
    required this.controller,
    this.required = false,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.prefixIcon,
    this.maxLines = 1,
    this.onChanged,
    this.helperText,
  });

  /// مفتاح ترجمة — بيستخدم كـ label وكـ hint.
  final String label;
  final TextEditingController controller;
  final bool required;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final IconData? prefixIcon;
  final int maxLines;
  final ValueChanged<String>? onChanged;

  /// سطر توضيحي صغير تحت الحقل (نص مترجم جاهز).
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppFieldLabel(label: label.tr(), required: required),
        SizedBox(height: 6.h),
        CustomTextFormField(
          controller: controller,
          hintText: label,
          validator: validator,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          prefixIcon: prefixIcon,
          borderColor: AppColors.border,
          backgroundColor: AppColors.bgSecondary,
          borderRadius: 12.r,
          maxLines: maxLines,
          onChanged: onChanged,
        ),
        if (helperText != null) ...[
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

/// عنوان حقل الفورم (مع * للمطلوب) — نفس اللي فوق [AppFormField]،
/// للحقول اللي مش نص (اختيار من ليستة، تاريخ...).
class AppFieldLabel extends StatelessWidget {
  const AppFieldLabel({
    super.key,
    required this.label,
    this.required = false,
    this.note,
  });

  /// نص مترجم جاهز.
  final String label;
  final bool required;

  /// ملاحظة صغيرة رمادي بعد العنوان — "(اختياري)" مثلاً (مترجمة جاهزة).
  final String? note;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: label,
        children: [
          if (required)
            const TextSpan(
              text: ' *',
              style: TextStyle(color: AppColors.error),
            ),
          if (note != null)
            TextSpan(
              text: ' $note',
              style: TextStyle(
                color: AppColors.textHint,
                fontSize: 11.sp,
                fontWeight: FontWeight.w400,
              ),
            ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTextTheme.caption.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
