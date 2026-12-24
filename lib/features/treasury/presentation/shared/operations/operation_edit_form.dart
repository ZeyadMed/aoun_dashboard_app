import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/extensions/extensions.dart';
import '../../../../../core/helpers/helpers.dart';
import '../../../../../core/widgets/widgets.dart';
import '../../../../contracts/presentation/shared/picker_fields.dart';
import '../../../models/treasury_operation_model.dart';
import '../logic/treasury_actions_bloc.dart';
import '../treasury_picker_field.dart';
import '../treasury_widgets.dart';
import 'action_error_text.dart';

/// فورم تعديل حركة: المبلغ، والتاريخ، والخزنة، والملاحظات.
///
/// - الخزنة بتتبعت **بس** لو المستخدم غيّرها (في التحويل بتنقل جانب
///   الحركة دي بس).
/// - التاريخ بيتبعت بس لو اتغيّر، عشان وقت الحركة الأصلي ميضيعش.
/// - الملاحظات بتتبعت دايماً (لو اتشالت السيرفر بيمسحها).
class OperationEditForm extends StatefulWidget {
  const OperationEditForm({super.key, required this.operation});

  final TreasuryOperation operation;

  @override
  State<OperationEditForm> createState() => _OperationEditFormState();
}

class _OperationEditFormState extends State<OperationEditForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount;
  late final TextEditingController _notes;
  late int? _treasuryId;
  late DateTime? _date;

  TreasuryOperation get _op => widget.operation;

  @override
  void initState() {
    super.initState();
    _amount = TextEditingController(text: AppFormat.editable(_op.amount));
    _notes = TextEditingController(text: _op.notes ?? _op.description);
    _treasuryId = _op.treasuryId == 0 ? null : _op.treasuryId;
    _date = _op.date;
  }

  @override
  void dispose() {
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  String? _validateAmount(String? text) {
    final value = AppFormat.parseNumber(text);
    if (value == null) return 'common.required_field'.tr();
    if (value <= 0) return 'treasury_common.amount_positive'.tr();
    return null;
  }

  bool _sameDay(DateTime? a, DateTime? b) =>
      a != null &&
      b != null &&
      a.year == b.year &&
      a.month == b.month &&
      a.day == b.day;

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final request = TreasuryOperationUpdateRequest(
      amount: AppFormat.parseNumber(_amount.text)!,
      notes: _notes.text,
      date: _sameDay(_date, _op.date) ? null : _date,
      treasuryId: _treasuryId == _op.treasuryId ? null : _treasuryId,
    );
    context.read<TreasuryActionsBloc>().add(
      RunTreasuryActionEvent(UpdateOperationAction(_op.id, request)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final amount = AppFormat.parseNumber(_amount.text) ?? 0;
    final isPayment = !_op.isReceipt;

    return Padding(
      // الشيت بتطلع فوق الكيبورد.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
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
                title: 'operations.edit_title'.tr(),
                subtitle: _op.referenceType.label,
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
                        TreasuryBanner.info(
                          message: 'operations.edit_hint'.tr(
                            namedArgs: {'type': _op.referenceType.label},
                          ),
                        ),
                        AppFormField(
                          label: 'treasury_common.amount',
                          controller: _amount,
                          required: true,
                          validator: _validateAmount,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: AppInputFormatters.decimal(),
                          prefixIcon: Icons.payments_outlined,
                          onChanged: (_) => setState(() {}),
                        ),
                        DatePickerField(
                          label: 'treasury_common.date',
                          value: _date,
                          onChanged: (d) => setState(() => _date = d),
                        ),
                        TreasuryPickerField(
                          selectedId: _treasuryId,
                          autoSelectSingle: false,
                          // الصرف بس اللي بيخرّج فلوس من الخزنة.
                          outgoing: isPayment ? amount : 0,
                          refund: isPayment
                              ? (_op.treasuryId, _op.amount)
                              : null,
                          onChanged: (id) => setState(() => _treasuryId = id),
                        ),
                        AppFormField(
                          label: 'treasury_common.notes',
                          controller: _notes,
                          maxLines: 2,
                          prefixIcon: Icons.notes_outlined,
                        ),
                        const TreasuryActionErrorText(),
                        TreasuryActionSubmitButton(onPressed: _submit),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
