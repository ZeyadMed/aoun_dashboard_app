import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/shareholder_model.dart';
import '../../../../shared/logic/capital_treasuries_bloc.dart';
import '../../../../shared/logic/shareholder_actions_bloc.dart';
import 'shareholder_form_controller.dart';
import 'shareholder_form_fields.dart';
import 'shareholder_form_listener.dart';

/// الفورم: الحقول وزرار الحفظ. الإضافة بتتأكد الأول بديالوج "هيتم إيداع X
/// في خزنة Y".
class ShareholderFormView extends StatefulWidget {
  const ShareholderFormView({super.key, required this.initial});

  /// `null` في الإضافة.
  final Shareholder? initial;

  @override
  State<ShareholderFormView> createState() => _ShareholderFormViewState();
}

class _ShareholderFormViewState extends State<ShareholderFormView> {
  final _formKey = GlobalKey<FormState>();
  late final ShareholderFormController _controller = ShareholderFormController(
    initial: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _treasuryName() {
    final treasuries = context.read<CapitalTreasuriesBloc>().state.data;
    for (final t in treasuries ?? const <CapitalTreasury>[]) {
      if (t.id == _controller.treasuryId) return t.name;
    }
    return '';
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final request = _controller.toRequest();
    final edit = widget.initial;
    final bloc = context.read<ShareholderActionsBloc>();
    if (edit != null) {
      bloc.add(UpdateShareholderEvent(edit.id, request));
      return;
    }

    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'shareholders.create_confirm_title'.tr(),
      message: 'shareholders.create_confirm_body'.tr(
        namedArgs: {
          'amount': AppFormat.money(request.contributedAmount),
          'treasury': _treasuryName(),
        },
      ),
      confirmLabel: 'common.confirm'.tr(),
      color: AppColors.mainAppColor,
    );
    if (confirmed) bloc.add(CreateShareholderEvent(request));
  }

  @override
  Widget build(BuildContext context) {
    return ShareholderFormListener(
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            context.contentHorizontalPadding(16.w),
            8.h,
            context.contentHorizontalPadding(16.w),
            24.h,
          ),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: context.isTablet ? 600 : double.infinity,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ShareholderFormFields(
                    controller: _controller,
                    initial: widget.initial,
                  ),
                  SizedBox(height: 24.h),
                  BlocBuilder<ShareholderActionsBloc, ShareholderActionsState>(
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
      ),
    );
  }
}
