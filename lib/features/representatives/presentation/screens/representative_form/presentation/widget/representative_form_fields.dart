import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/helpers/validators.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import 'representative_form_controller.dart';
import 'representative_form_selectors.dart';

/// أقسام الفورم: البيانات الأساسية، وحساب الدخول، والعمل (الصلاحيات
/// والحالة والنسبة والتقييم).
class RepresentativeFormFields extends StatelessWidget {
  const RepresentativeFormFields({
    super.key,
    required this.controller,
    required this.isEdit,
  });

  final RepresentativeFormController controller;
  final bool isEdit;

  static String? _required(String? v) => Validators.validateEmpty(v?.trim());

  @override
  Widget build(BuildContext context) {
    final c = controller;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16.h,
      children: [
        AppFormSection(
          title: 'representatives.section_basic'.tr(),
          icon: Icons.person_outline,
          children: [
            AppFormField(
              label: 'representatives.full_name',
              controller: c.fullName,
              required: true,
              validator: _required,
              prefixIcon: Icons.badge_outlined,
            ),
            AppFormField(
              label: 'representatives.phone',
              controller: c.phoneNumber,
              required: true,
              validator: (v) => Validators.phoneNumberValidator(
                v?.trim(),
                original: c.originalPhone,
              ),
              keyboardType: TextInputType.phone,
              inputFormatters: AppInputFormatters.phone(),
              helperText: 'common.phone_hint'.tr(),
              prefixIcon: Icons.phone_outlined,
            ),
          ],
        ),
        AppFormSection(
          title: 'representatives.section_account'.tr(),
          icon: Icons.lock_outline,
          children: [
            AppFormField(
              label: 'representatives.email',
              controller: c.email,
              required: true,
              validator: (v) => Validators.emailValidator(v?.trim()),
              keyboardType: TextInputType.emailAddress,
              prefixIcon: Icons.email_outlined,
            ),
            AccountPasswordField(controller: c.password, isEdit: isEdit),
          ],
        ),
        AppFormSection(
          title: 'representatives.section_work'.tr(),
          icon: Icons.work_outline,
          children: [RepresentativeFormSelectors(controller: c)],
        ),
      ],
    );
  }
}

/// كلمة المرور بزرار إظهار وإخفاء. في التعديل اختيارية، وتحتها "اتركه فاضي
/// للإبقاء على الحالي".
class AccountPasswordField extends StatelessWidget {
  const AccountPasswordField({
    super.key,
    required this.controller,
    required this.isEdit,
  });

  final TextEditingController controller;
  final bool isEdit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppFieldLabel(
          label: 'representatives.password'.tr(),
          required: !isEdit,
        ),
        SizedBox(height: 6.h),
        PasswordTextFormField(
          controller: controller,
          hintText: 'representatives.password',
          validator: (v) => Validators.accountPassword(v, required: !isEdit),
          borderColor: AppColors.border,
          borderRadius: 12.r,
        ),
        SizedBox(height: 4.h),
        Text(
          (isEdit
                  ? 'representatives.password_keep_hint'
                  : 'representatives.password_rules')
              .tr(),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
        ),
      ],
    );
  }
}
