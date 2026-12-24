import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../models/treasury_model.dart';
import '../../../../shared/logic/treasury_actions_bloc.dart';
import 'treasury_form_controller.dart';
import 'treasury_form_fields.dart';
import 'treasury_form_listener.dart';
import 'treasury_form_submit_button.dart';

/// الفورم نفسه: الحقول وزرار الحفظ، والحفظ بيروح لـ [TreasuryActionsBloc]
/// (إضافة لو [treasuryId] = `null`، وتعديل غير كده).
class TreasuryFormView extends StatefulWidget {
  const TreasuryFormView({
    super.key,
    required this.treasuryId,
    required this.initial,
  });

  final int? treasuryId;
  final Treasury? initial;

  @override
  State<TreasuryFormView> createState() => _TreasuryFormViewState();
}

class _TreasuryFormViewState extends State<TreasuryFormView> {
  final _formKey = GlobalKey<FormState>();
  late final TreasuryFormController _controller = TreasuryFormController(
    initial: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final request = _controller.toRequest();
    final id = widget.treasuryId;
    context.read<TreasuryActionsBloc>().add(
      RunTreasuryActionEvent(
        id == null
            ? CreateTreasuryAction(request)
            : UpdateTreasuryAction(id, request),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return TreasuryFormListener(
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
                  TreasuryFormFields(
                    controller: _controller,
                    initial: widget.initial,
                  ),
                  SizedBox(height: 24.h),
                  TreasuryFormSubmitButton(onPressed: _submit),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
