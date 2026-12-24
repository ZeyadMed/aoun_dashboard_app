import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../shared/client_form_validators.dart';
import '../logic/client_actions_bloc.dart';

/// BottomSheet تغيير كلمة المرور: كلمة المرور والتأكيد.
///
/// بيستخدم نفس [ClientActionsBloc] بتاع الشاشة. لما الطلب ينجح بيقفل
/// نفسه، والشاشة بتعرض رسالة النجاح. الخطأ بيتعرض جوه الـ sheet لأن
/// الـ SnackBar بيبقى مستخبي وراها.
class ChangePasswordSheet extends StatefulWidget {
  const ChangePasswordSheet({super.key, required this.clientId});

  final int clientId;

  static Future<void> show(BuildContext context, {required int clientId}) {
    final bloc = context.read<ClientActionsBloc>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: ChangePasswordSheet(clientId: clientId),
      ),
    );
  }

  @override
  State<ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<ChangePasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  /// الـ bloc مشترك مع الشاشة، فحالته بتفضل `failure` من محاولة قديمة.
  /// من غير الفلاج ده الـ sheet لو اتفتح تاني كان بيعرض الخطأ القديم.
  bool _submitted = false;

  @override
  void dispose() {
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    _submitted = true;
    context.read<ClientActionsBloc>().add(
          ChangeClientPasswordEvent(
            widget.clientId,
            newPassword: _passwordCtrl.text,
          ),
        );
  }

  bool _isPasswordState(ClientActionsState state) =>
      state.data == ClientAction.changePassword;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ClientActionsBloc, ClientActionsState>(
      listenWhen: (previous, current) =>
          _isPasswordState(current) &&
          previous.status != current.status &&
          current.status == Status.success,
      listener: (context, state) => Navigator.of(context).pop(),
      buildWhen: (previous, current) =>
          _isPasswordState(current) && previous.status != current.status,
      builder: (context, state) {
        final loading =
            _isPasswordState(state) && state.status == Status.loading;
        final error = _submitted &&
                _isPasswordState(state) &&
                state.status == Status.failure
            ? state.errorMessage
            : null;

        return Padding(
          // الكيبورد بيزق الـ sheet لفوق بدل ما يغطي الحقول.
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 20.h),
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: context.isTablet ? 600 : double.infinity,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const AppSheetHandle(),
                      SizedBox(height: 16.h),
                      Text(
                        'clients.change_password'.tr(),
                        style: AppTextTheme.h4,
                      ),
                      SizedBox(height: 16.h),
                      PasswordTextFormField(
                        controller: _passwordCtrl,
                        hintText: 'clients.password',
                        validator: ClientFormValidators.password,
                      ),
                      SizedBox(height: 12.h),
                      PasswordTextFormField(
                        controller: _confirmCtrl,
                        hintText: 'clients.confirm_password',
                        validator: (value) => ClientFormValidators.confirm(
                          value,
                          _passwordCtrl.text,
                        ),
                      ),
                      if (error != null) ...[
                        SizedBox(height: 12.h),
                        Text(
                          error,
                          style: AppTextTheme.caption.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ],
                      SizedBox(height: 20.h),
                      AppSubmitButton(
                        label: 'common.save'.tr(),
                        loading: loading,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
