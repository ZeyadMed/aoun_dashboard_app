import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/representative_model.dart';
import '../logic/representative_form_bloc.dart';
import '../widget/representative_form_controller.dart';
import '../widget/representative_form_fields.dart';
import '../widget/representative_form_listener.dart';
import '../widget/representative_form_loader.dart';
import '../widget/representative_form_submit_button.dart';

/// فورم إضافة مندوب ([representativeId] = `null`) أو تعديله. محتاج
/// `UserManagement`.
class RepresentativeFormScreen extends StatelessWidget {
  const RepresentativeFormScreen({
    super.key,
    this.representativeId,
    this.initial,
    this.deactivate = false,
  });

  final int? representativeId;

  /// بيانات المندوب الحالية (من التفاصيل). لو `null` في التعديل،
  /// [RepresentativeFormLoader] بيجيبها الأول.
  final Representative? initial;

  /// جاي من "تغيير الحالة لغير نشط" بدل الحذف: الحالة بتبدأ "غير نشط".
  final bool deactivate;

  bool get _isEdit => representativeId != null;

  @override
  Widget build(BuildContext context) {
    final title =
        _isEdit ? 'representatives.edit_title' : 'representatives.add_title';

    if (!getIt<PermissionsService>().canManageRepresentatives) {
      return Scaffold(
        appBar: CustomAppBar(title: title),
        body: const NoPermissionView(),
      );
    }

    Widget form(Representative? rep) => BlocProvider<RepresentativeFormBloc>(
          create: (_) => getIt<RepresentativeFormBloc>(),
          child: _RepresentativeFormView(
            representativeId: representativeId,
            initial: rep,
            deactivate: deactivate,
          ),
        );

    return Scaffold(
      appBar: CustomAppBar(title: title),
      body: _isEdit && initial == null
          ? RepresentativeFormLoader(
              representativeId: representativeId!,
              builder: form,
            )
          : form(initial),
    );
  }
}

class _RepresentativeFormView extends StatefulWidget {
  const _RepresentativeFormView({
    required this.representativeId,
    required this.initial,
    required this.deactivate,
  });

  final int? representativeId;
  final Representative? initial;
  final bool deactivate;

  @override
  State<_RepresentativeFormView> createState() =>
      _RepresentativeFormViewState();
}

class _RepresentativeFormViewState extends State<_RepresentativeFormView> {
  final _formKey = GlobalKey<FormState>();
  late final RepresentativeFormController _controller =
      RepresentativeFormController(
    initial: widget.initial,
    deactivate: widget.deactivate,
  );

  bool get _isEdit => widget.representativeId != null;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    context.read<RepresentativeFormBloc>().add(
          SubmitRepresentativeFormEvent(
            _controller.toRequest(),
            representativeId: widget.representativeId,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return RepresentativeFormListener(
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
                  RepresentativeFormFields(
                    controller: _controller,
                    isEdit: _isEdit,
                  ),
                  SizedBox(height: 24.h),
                  RepresentativeFormSubmitButton(onPressed: _submit),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
