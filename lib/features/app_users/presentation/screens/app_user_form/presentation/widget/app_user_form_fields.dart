import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/helpers/validators.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../representatives/presentation/screens/representative_form/presentation/widget/representative_form_fields.dart';
import '../../../../../models/app_user_model.dart';
import '../../../../shared/logic/app_roles_bloc.dart';

/// الإيميل والموبايل وكلمة المرور والدور.
class AppUserFormFields extends StatelessWidget {
  const AppUserFormFields({
    super.key,
    required this.email,
    required this.phone,
    this.originalPhone,
    required this.password,
    required this.role,
    required this.onRoleChanged,
    required this.isEdit,
  });

  final TextEditingController email;
  final TextEditingController phone;

  /// الرقم المحفوظ في التعديل.
  final String? originalPhone;
  final TextEditingController password;
  final String? role;
  final ValueChanged<String?> onRoleChanged;
  final bool isEdit;

  @override
  Widget build(BuildContext context) {
    return AppFormSection(
      title: 'app_users.section_account'.tr(),
      icon: Icons.manage_accounts_outlined,
      children: [
        AppFormField(
          label: 'representatives.email',
          controller: email,
          required: true,
          validator: (v) => Validators.emailValidator(v?.trim()),
          keyboardType: TextInputType.emailAddress,
          prefixIcon: Icons.email_outlined,
        ),
        AppFormField(
          label: 'representatives.phone',
          controller: phone,
          required: true,
          validator: (v) => Validators.phoneNumberValidator(
            v?.trim(),
            original: originalPhone,
          ),
          keyboardType: TextInputType.phone,
          inputFormatters: AppInputFormatters.phone(),
          helperText: 'common.phone_hint'.tr(),
          prefixIcon: Icons.phone_outlined,
        ),
        AccountPasswordField(controller: password, isEdit: isEdit),
        _RoleField(role: role, onChanged: onRoleChanged),
      ],
    );
  }
}

/// الأدوار من `app-users/roles` من غير "مندوب"، وتحتها رابط لإضافة مندوب.
class _RoleField extends StatelessWidget {
  const _RoleField({required this.role, required this.onChanged});

  final String? role;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppRolesBloc, AppRolesState>(
      builder: (context, state) {
        final roles = (state.data ?? const <AppRole>[])
            .where((r) => !r.isRepresentative)
            .toList();
        final selected = roles.any((r) => r.id == role) ? role : null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppFieldLabel(label: 'app_users.role'.tr(), required: true),
            SizedBox(height: 6.h),
            DropdownButtonFormField<String>(
              key: ValueKey('roles-${roles.length}'),
              initialValue: selected,
              isExpanded: true,
              validator: (v) => v == null ? 'common.required_field'.tr() : null,
              onChanged: onChanged,
              hint: Text(
                state.status == Status.loading
                    ? 'common.loading'.tr()
                    : 'app_users.choose_role'.tr(),
                style: AppTextTheme.caption,
              ),
              decoration: InputDecoration(
                prefixIcon: Icon(
                  Icons.shield_outlined,
                  size: 18.sp,
                  color: AppColors.textHint,
                ),
                filled: true,
                fillColor: AppColors.bgSecondary,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: BorderSide(color: AppColors.border),
                ),
              ),
              items: [
                for (final r in roles)
                  DropdownMenuItem(
                    value: r.id,
                    child: Text(
                      r.nameAr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.body2,
                    ),
                  ),
              ],
            ),
            if (state.status == Status.failure)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => context
                      .read<AppRolesBloc>()
                      .add(const LoadAppRolesEvent()),
                  icon: Icon(Icons.refresh, size: 16.sp),
                  label: Text('common.retry'.tr(), style: AppTextTheme.caption),
                ),
              ),
            SizedBox(height: 6.h),
            InkWell(
              onTap: () => context.push(AppRouter.representativeCreate),
              child: Text(
                'app_users.representative_hint'.tr(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.caption.copyWith(
                  fontSize: 11.sp,
                  color: AppColors.mainAppColor,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
