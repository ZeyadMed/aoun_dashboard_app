import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../models/voucher_model.dart';
import '../../../../shared/logic/treasury_actions_bloc.dart';
import 'voucher_form_controller.dart';
import 'voucher_form_fields.dart';
import 'voucher_form_listener.dart';
import 'voucher_form_submit_button.dart';

/// الفورم نفسه — محتاج `TreasuriesBloc` و[TreasuryActionsBloc]
/// و`CapitalClassificationsBloc` فوقه.
class VoucherFormView extends StatefulWidget {
  const VoucherFormView({super.key, this.voucher});

  /// السند اللي بيتعدّل، و`null` في السند الجديد.
  final Voucher? voucher;

  @override
  State<VoucherFormView> createState() => _VoucherFormViewState();
}

class _VoucherFormViewState extends State<VoucherFormView> {
  final _formKey = GlobalKey<FormState>();
  late final VoucherFormController _controller = VoucherFormController(
    voucher: widget.voucher,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final voucher = widget.voucher;
    final action = voucher == null
        ? CreateVoucherAction(_controller.toCreateRequest())
        : UpdateVoucherAction(voucher.id, _controller.toUpdateRequest());
    context.read<TreasuryActionsBloc>().add(RunTreasuryActionEvent(action));
  }

  @override
  Widget build(BuildContext context) {
    return VoucherFormListener(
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
                  VoucherFormFields(controller: _controller),
                  SizedBox(height: 24.h),
                  VoucherFormSubmitButton(onPressed: _submit),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
