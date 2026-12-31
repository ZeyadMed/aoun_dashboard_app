import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/enum/status.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/helpers/helpers.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../clients/presentation/shared/client_form_validators.dart';
import '../../../suppliers/presentation/shared/sheet_error_text.dart';
import '../../models/sub_account_model.dart';
import 'logic/sub_account_form_bloc.dart';
import 'sub_account_owner_field.dart';
import 'sub_account_widgets.dart';

/// محتوى شيت الحساب الفرعي: الاسم، والموبايل (رقم مصري 11 خانة — السيرفر
/// مش بيتأكد من الشكل)، و"تابع لـ" (مخفي للمندوب).
class SubAccountFormView extends StatefulWidget {
  const SubAccountFormView({
    super.key,
    this.account,
    required this.canAssignOwner,
  });

  final SubAccount? account;
  final bool canAssignOwner;

  @override
  State<SubAccountFormView> createState() => _SubAccountFormViewState();
}

class _SubAccountFormViewState extends State<SubAccountFormView> {
  static const int _nameMax = 200;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;

  /// `0` = الإدارة.
  late int _ownerId;

  bool get _isEdit => widget.account != null;

  @override
  void initState() {
    super.initState();
    final a = widget.account;
    _name = TextEditingController(text: a?.name ?? '');
    _phone = TextEditingController(text: a?.phoneNumber ?? '');
    _ownerId = a?.representativeId ?? SubAccountsFilter.managementId;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final required = ClientFormValidators.required(value);
    if (required != null) return required;
    if (value!.trim().length > _nameMax) {
      return 'sub_accounts.name_max'.tr();
    }
    return null;
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<SubAccountFormBloc>().add(
      SaveSubAccountEvent(
        SubAccountFormRequest(
          name: _name.text,
          phoneNumber: _phone.text,
          // المندوب: السيرفر بيتجاهله، فمش بيتبعت.
          representativeId: widget.canAssignOwner ? _ownerId : null,
        ),
        subAccountId: widget.account?.id,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<SubAccountFormBloc, SubAccountFormState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: (context, state) {
        final saved = state.data;
        if (state.status == Status.success && saved != null) {
          Navigator.of(context).pop(saved);
        }
      },
      child: Padding(
        padding: EdgeInsets.only(
          bottom: context.sheetBottomInset,
        ),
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
                  title: (_isEdit ? 'sub_accounts.edit' : 'sub_accounts.add')
                      .tr(),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      16.w,
                      0,
                      16.w,
                      16.h,
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 14.h,
                        children: [
                          AppFormField(
                            label: 'sub_accounts.name',
                            controller: _name,
                            required: true,
                            validator: _validateName,
                            prefixIcon: Icons.account_circle_outlined,
                          ),
                          AppFormField(
                            label: 'sub_accounts.phone',
                            controller: _phone,
                            required: true,
                            keyboardType: TextInputType.phone,
                            inputFormatters: AppInputFormatters.phone(),
                            helperText: 'common.phone_hint'.tr(),
                            prefixIcon: Icons.phone_outlined,
                            validator: (v) => ClientFormValidators.phone(
                              v,
                              original: widget.account?.phoneNumber,
                            ),
                          ),
                          if (widget.canAssignOwner)
                            SubAccountOwnerField(
                              selectedId: _ownerId,
                              fallbackName: widget.account?.representativeName,
                              onChanged: (id) => setState(() => _ownerId = id),
                            ),
                          if (!_isEdit)
                            SubAccountInfoLine(
                              icon: Icons.info_outline,
                              text: 'sub_accounts.owner_hint'.tr(),
                            ),
                          const SheetErrorText<
                            SubAccountFormBloc,
                            SubAccountFormState
                          >(),
                          BlocBuilder<SubAccountFormBloc, SubAccountFormState>(
                            buildWhen: (p, c) => p.status != c.status,
                            builder: (context, state) => AppSubmitButton(
                              label: 'common.save'.tr(),
                              loading:
                                  state.status == Status.loading ||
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
