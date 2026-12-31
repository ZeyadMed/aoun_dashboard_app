import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../models/app_user_model.dart';
import '../logic/app_user_form_bloc.dart';
import 'app_user_form_fields.dart';
import 'app_user_form_listener.dart';
import 'app_user_form_submit_button.dart';

/// الفورم: الحقول وزرار الحفظ جوه scroll، ومتوسّط على التابلت.
class AppUserFormView extends StatefulWidget {
  const AppUserFormView({super.key, required this.userId, this.initial});

  final String? userId;
  final AppUser? initial;

  @override
  State<AppUserFormView> createState() => _AppUserFormViewState();
}

class _AppUserFormViewState extends State<AppUserFormView> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initial?.email);
  late final _phone = TextEditingController(text: widget.initial?.phoneNumber);
  final _password = TextEditingController();
  late String? _role = widget.initial?.role;

  bool get _isEdit => widget.userId != null;

  @override
  void dispose() {
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    context.read<AppUserFormBloc>().add(
          SubmitAppUserFormEvent(
            AppUserFormRequest(
              email: _email.text,
              phoneNumber: _phone.text,
              password: _password.text,
              role: _role!,
            ),
            userId: widget.userId,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return AppUserFormListener(
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: context.isTablet ? 600 : double.infinity,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppUserFormFields(
                    email: _email,
                    phone: _phone,
                    originalPhone: widget.initial?.phoneNumber,
                    password: _password,
                    role: _role,
                    onRoleChanged: (r) => setState(() => _role = r),
                    isEdit: _isEdit,
                  ),
                  SizedBox(height: 24.h),
                  AppUserFormSubmitButton(onPressed: _submit),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
