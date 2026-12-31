import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/enum/status.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/helpers/helpers.dart';
import '../../../../core/http/failure.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../clients/presentation/shared/client_form_validators.dart';
import '../../models/supplier_model.dart';
import 'logic/supplier_form_bloc.dart';
import 'sheet_error_text.dart';

/// محتوى شيت المورد: الاسم والموبايل والعنوان (التلاتة مطلوبين).
///
/// 409 "يوجد مورد آخر بنفس رقم الهاتف." بيظهر تحت حقل الموبايل، وأي خطأ
/// تاني تحت الفورم (الـ SnackBar بيبقى ورا الشيت).
class SupplierFormView extends StatefulWidget {
  const SupplierFormView({super.key, this.supplier});

  final Supplier? supplier;

  @override
  State<SupplierFormView> createState() => _SupplierFormViewState();
}

class _SupplierFormViewState extends State<SupplierFormView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _address;

  /// رسالة السيرفر لو الموبايل مكرر — بتتمسح أول ما المستخدم يعدّله.
  String? _phoneServerError;

  bool get _isEdit => widget.supplier != null;

  @override
  void initState() {
    super.initState();
    final s = widget.supplier;
    _name = TextEditingController(text: s?.fullName ?? '');
    _phone = TextEditingController(text: s?.phoneNumber ?? '');
    _address = TextEditingController(text: s?.address ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<SupplierFormBloc>().add(
      SaveSupplierEvent(
        SupplierFormRequest(
          fullName: _name.text,
          phoneNumber: _phone.text,
          address: _address.text,
        ),
        supplierId: widget.supplier?.id,
      ),
    );
  }

  void _onState(BuildContext context, SupplierFormState state) {
    final saved = state.data;
    if (state.status == Status.success && saved != null) {
      Navigator.of(context).pop(saved);
    } else if (state.status == Status.failure) {
      final failure = state.failure;
      if (failure is ValidationFailure && failure.isConflict) {
        setState(() => _phoneServerError = failure.message);
        _formKey.currentState!.validate();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SupplierFormBloc, SupplierFormState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: _onState,
      child: Padding(
        padding: EdgeInsets.only(bottom: context.sheetBottomInset),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: context.isTablet ? 600 : double.infinity,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSheetHeader(
                  title: (_isEdit ? 'suppliers.edit' : 'suppliers.add').tr(),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsetsDirectional.fromSTEB(16.w, 0, 16.w, 16.h),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 14.h,
                        children: [
                          AppFormField(
                            label: 'suppliers.full_name',
                            controller: _name,
                            required: true,
                            validator: ClientFormValidators.required,
                            prefixIcon: Icons.store_outlined,
                          ),
                          AppFormField(
                            label: 'suppliers.phone',
                            controller: _phone,
                            required: true,
                            keyboardType: TextInputType.phone,
                            inputFormatters: AppInputFormatters.phone(),
                            helperText: 'common.phone_hint'.tr(),
                            prefixIcon: Icons.phone_outlined,
                            validator: (value) =>
                                _phoneServerError ??
                                ClientFormValidators.phone(
                                  value,
                                  original: widget.supplier?.phoneNumber,
                                ),
                            onChanged: (_) {
                              if (_phoneServerError != null) {
                                setState(() => _phoneServerError = null);
                              }
                            },
                          ),
                          AppFormField(
                            label: 'suppliers.address',
                            controller: _address,
                            required: true,
                            validator: ClientFormValidators.required,
                            prefixIcon: Icons.location_on_outlined,
                            maxLines: 2,
                          ),
                          SheetErrorText<SupplierFormBloc, SupplierFormState>(
                            // الموبايل المكرر بيظهر تحت الحقل نفسه.
                            hideWhen: (state) {
                              final f = state.failure;
                              return f is ValidationFailure && f.isConflict;
                            },
                          ),
                          BlocBuilder<SupplierFormBloc, SupplierFormState>(
                            buildWhen: (p, c) => p.status != c.status,
                            builder: (context, state) => AppSubmitButton(
                              label: 'common.save'.tr(),
                              loading: state.status == Status.loading ||
                                  state.status == Status.success,
                              onPressed: _submit,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
