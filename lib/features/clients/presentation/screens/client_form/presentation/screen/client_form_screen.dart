import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/client_details_model.dart';
import '../logic/client_form_bloc.dart';
import '../widget/client_form_controllers.dart';
import '../widget/client_form_fields.dart';
import '../widget/client_form_image_picker.dart';
import '../widget/client_form_listener.dart';
import '../widget/client_form_loader.dart';
import '../widget/client_form_submit_button.dart';

/// فورم إضافة عميل ([clientId] = `null`) أو تعديله.
///
/// محتاج صلاحية `Clients.FullAccess`.
class ClientFormScreen extends StatelessWidget {
  const ClientFormScreen({super.key, this.clientId, this.initial});

  final int? clientId;

  /// بيانات العميل الحالية (من شاشة التفاصيل). لو `null` في التعديل،
  /// [ClientFormLoader] بيجيبها الأول.
  final ClientDetails? initial;

  bool get _isEdit => clientId != null;

  @override
  Widget build(BuildContext context) {
    final title = _isEdit ? 'clients.edit_title' : 'clients.add_title';

    if (!getIt<PermissionsService>().canManageClients) {
      return Scaffold(
        appBar: CustomAppBar(title: title),
        body: const NoPermissionView(),
      );
    }

    Widget form(ClientDetails? client) => BlocProvider<ClientFormBloc>(
          create: (_) => getIt<ClientFormBloc>(),
          child: _ClientFormView(clientId: clientId, initial: client),
        );

    return Scaffold(
      appBar: CustomAppBar(title: title),
      body: _isEdit && initial == null
          ? ClientFormLoader(clientId: clientId!, builder: form)
          : form(initial),
    );
  }
}

class _ClientFormView extends StatefulWidget {
  const _ClientFormView({required this.clientId, required this.initial});

  final int? clientId;
  final ClientDetails? initial;

  @override
  State<_ClientFormView> createState() => _ClientFormViewState();
}

class _ClientFormViewState extends State<_ClientFormView> {
  final _formKey = GlobalKey<FormState>();
  late final ClientFormControllers _controllers = ClientFormControllers();
  File? _image;

  bool get _isEdit => widget.clientId != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    if (initial != null) _controllers.fill(initial);
  }

  @override
  void dispose() {
    _controllers.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    context.read<ClientFormBloc>().add(
          SubmitClientFormEvent(
            _controllers.toRequest(isEdit: _isEdit, image: _image),
            clientId: widget.clientId,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return ClientFormListener(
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
                  ClientFormImagePicker(
                    name: widget.initial?.fullName ?? '',
                    imageUrl: widget.initial?.imageUrl,
                    image: _image,
                    onPicked: (file) => setState(() => _image = file),
                  ),
                  SizedBox(height: 20.h),
                  ClientFormFields(controllers: _controllers, isEdit: _isEdit),
                  SizedBox(height: 24.h),
                  ClientFormSubmitButton(onPressed: _submit),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
