import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../logic/login_bloc.dart';
import 'login_fields.dart';
import 'login_submit_button.dart';

/// الفورم: الإيميل، وكلمة المرور، و"تذكرني"، وزرار الدخول.
class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _rememberMe = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<LoginBloc>().add(
          LoginEvent(
            email: _emailCtrl.text.trim(),
            password: _passwordCtrl.text,
            rememberMe: _rememberMe,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(22.w),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: context.isTablet ? 480 : double.infinity,
          ),
          child: AutofillGroup(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: 8.h),
                  LoginEmailField(controller: _emailCtrl),
                  SizedBox(height: 16.h),
                  LoginPasswordField(
                    controller: _passwordCtrl,
                    onSubmitted: _submit,
                  ),
                  SizedBox(height: 8.h),
                  _RememberMe(
                    value: _rememberMe,
                    onChanged: (v) => setState(() => _rememberMe = v),
                  ),
                  SizedBox(height: 20.h),
                  LoginSubmitButton(onPressed: _submit),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RememberMe extends StatelessWidget {
  const _RememberMe({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(8.r),
      child: Row(
        children: [
          Checkbox(
            value: value,
            activeColor: AppColors.mainAppColor,
            onChanged: (v) => onChanged(v ?? true),
          ),
          Expanded(
            child: Text(
              'auth.remember_me'.tr(),
              style: AppTextTheme.body2,
            ),
          ),
        ],
      ),
    );
  }
}
