import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';

final RegExp _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

InputDecoration _decoration({
  required String hint,
  required IconData icon,
  Widget? suffix,
}) =>
    InputDecoration(
      hintText: hint,
      hintStyle: AppTextTheme.caption.copyWith(color: AppColors.textHint),
      isDense: true,
      filled: true,
      fillColor: AppColors.bgSecondary,
      contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
      prefixIcon: Icon(icon, size: 18.sp, color: AppColors.textHint),
      suffixIcon: suffix,
      errorStyle: AppTextTheme.caption.copyWith(
        color: AppColors.error,
        fontSize: 11.sp,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12.r),
        borderSide: const BorderSide(color: AppColors.mainAppColor),
      ),
    );

/// حقل الإيميل — الإيميل بيتكتب من الشمال لليمين حتى في الواجهة العربية.
class LoginEmailField extends StatelessWidget {
  const LoginEmailField({super.key, required this.controller});

  final TextEditingController controller;

  String? _validate(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'auth.email_required'.tr();
    if (!_emailRegex.hasMatch(v)) return 'auth.email_invalid'.tr();
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppFieldLabel(label: 'auth.email_label'.tr(), required: true),
        SizedBox(height: 6.h),
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email, AutofillHints.username],
          autocorrect: false,
          textDirection: TextDirection.ltr,
          style: AppTextTheme.body2,
          validator: _validate,
          decoration: _decoration(
            hint: 'auth.email_hint'.tr(),
            icon: Icons.alternate_email,
          ),
        ),
      ],
    );
  }
}

/// حقل كلمة المرور بزرار إظهار/إخفاء.
class LoginPasswordField extends StatefulWidget {
  const LoginPasswordField({
    super.key,
    required this.controller,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final VoidCallback onSubmitted;

  @override
  State<LoginPasswordField> createState() => _LoginPasswordFieldState();
}

class _LoginPasswordFieldState extends State<LoginPasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppFieldLabel(label: 'auth.password_label'.tr(), required: true),
        SizedBox(height: 6.h),
        TextFormField(
          controller: widget.controller,
          obscureText: _obscure,
          keyboardType: TextInputType.visiblePassword,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.password],
          textDirection: TextDirection.ltr,
          style: AppTextTheme.body2,
          onFieldSubmitted: (_) => widget.onSubmitted(),
          validator: (v) =>
              (v == null || v.isEmpty) ? 'auth.password_required'.tr() : null,
          decoration: _decoration(
            hint: '••••••••',
            icon: Icons.lock_outline,
            suffix: IconButton(
              tooltip: (_obscure ? 'auth.show_password' : 'auth.hide_password')
                  .tr(),
              onPressed: () => setState(() => _obscure = !_obscure),
              icon: Icon(
                _obscure
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 18.sp,
                color: AppColors.textHint,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
