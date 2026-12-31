import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../shared/client_form_validators.dart';
import 'client_form_controllers.dart';

/// أقسام الفورم الثلاثة: الأساسية، التواصل، والعنوان التفصيلي.
class ClientFormFields extends StatelessWidget {
  const ClientFormFields({
    super.key,
    required this.controllers,
    required this.isEdit,
  });

  final ClientFormControllers controllers;

  /// في التعديل حقل كلمة المرور مش بيظهر (ليها شاشة لوحدها).
  final bool isEdit;

  @override
  Widget build(BuildContext context) {
    final c = controllers;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16.h,
      children: [
        AppFormSection(
          title: 'clients.section_basic'.tr(),
          icon: Icons.person_outline,
          children: [
            AppFormField(
              label: 'clients.full_name',
              controller: c.fullName,
              required: true,
              validator: ClientFormValidators.required,
              prefixIcon: Icons.badge_outlined,
            ),
            AppFormField(
              label: 'clients.phone',
              controller: c.phoneNumber,
              required: true,
              validator: (v) =>
                  ClientFormValidators.phone(v, original: c.originalPhone),
              keyboardType: TextInputType.phone,
              inputFormatters: AppInputFormatters.phone(),
              helperText: 'common.phone_hint'.tr(),
              prefixIcon: Icons.phone_outlined,
            ),
            if (!isEdit) _PasswordField(controller: c.password),
            AppFormField(
              label: 'clients.address',
              controller: c.address,
              required: true,
              validator: ClientFormValidators.required,
              keyboardType: TextInputType.streetAddress,
              prefixIcon: Icons.location_on_outlined,
              maxLines: 2,
            ),
          ],
        ),
        AppFormSection(
          title: 'clients.section_contact'.tr(),
          icon: Icons.contact_phone_outlined,
          children: [
            AppFormField(
              label: 'clients.whatsapp_number',
              controller: c.whatsappNumber,
              validator: (v) => ClientFormValidators.optionalPhone(
                v,
                original: c.originalWhatsapp,
              ),
              keyboardType: TextInputType.phone,
              inputFormatters: AppInputFormatters.phone(),
              helperText: 'common.phone_hint'.tr(),
              prefixIcon: Icons.chat_outlined,
            ),
            AppFormField(
              label: 'clients.email',
              controller: c.email,
              validator: ClientFormValidators.optionalEmail,
              keyboardType: TextInputType.emailAddress,
              prefixIcon: Icons.email_outlined,
            ),
            AppFormField(
              label: 'clients.national_id',
              controller: c.nationalId,
              validator: ClientFormValidators.optionalNationalId,
              keyboardType: TextInputType.number,
              inputFormatters: AppInputFormatters.nationalId(),
              prefixIcon: Icons.credit_card_outlined,
            ),
            AppFormField(
              label: 'clients.client_code',
              controller: c.clientCode,
              prefixIcon: Icons.tag,
            ),
            AppFormField(
              label: 'clients.occupation',
              controller: c.occupation,
              prefixIcon: Icons.work_outline,
            ),
          ],
        ),
        AppFormSection(
          title: 'clients.section_address'.tr(),
          icon: Icons.home_work_outlined,
          children: [
            AppFormField(
              label: 'clients.region',
              controller: c.region,
              prefixIcon: Icons.map_outlined,
            ),
            // عمارة / دور / شقة جنب بعض — قصيرة كفاية حتى على 320px.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8.w,
              children: [
                Expanded(
                  child: AppFormField(
                    label: 'clients.building',
                    controller: c.building,
                    inputFormatters: [EnglishDigitsInputFormatter()],
                  ),
                ),
                Expanded(
                  child: AppFormField(
                    label: 'clients.floor',
                    controller: c.floor,
                    inputFormatters: [EnglishDigitsInputFormatter()],
                  ),
                ),
                Expanded(
                  child: AppFormField(
                    label: 'clients.department',
                    controller: c.department,
                    inputFormatters: [EnglishDigitsInputFormatter()],
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

/// كلمة المرور — في الإضافة بس، بـ `PasswordTextFormField` الموجود في core.
class _PasswordField extends StatelessWidget {
  const _PasswordField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text.rich(
          TextSpan(
            text: 'clients.password'.tr(),
            children: const [
              TextSpan(text: ' *', style: TextStyle(color: AppColors.error)),
            ],
          ),
          style: AppTextTheme.caption.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 6.h),
        PasswordTextFormField(
          controller: controller,
          hintText: 'clients.password',
          validator: ClientFormValidators.password,
          borderColor: AppColors.border,
          borderRadius: 12.r,
        ),
      ],
    );
  }
}
