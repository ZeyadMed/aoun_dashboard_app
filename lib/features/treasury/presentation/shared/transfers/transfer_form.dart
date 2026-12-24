import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/extensions/extensions.dart';
import '../../../../../core/helpers/helpers.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_theme.dart';
import '../../../../../core/widgets/widgets.dart';
import '../../../../contracts/presentation/shared/picker_fields.dart';
import '../../../models/treasury_transfer_model.dart';
import '../logic/treasury_actions_bloc.dart';
import '../operations/action_error_text.dart';
import '../treasury_picker_field.dart';

/// فورم التحويل: من / إلى (الخزنة "من" متظهرش في "إلى")، وزرار ⇅ يبدّلهم،
/// والمبلغ، والتاريخ، والملاحظات (بتتبعت دايماً لأنها بتتستبدل في التعديل).
///
/// تحذير "الرصيد سيصبح بالسالب" بيظهر تحت "من" — تنبيه مش منع.
class TransferForm extends StatefulWidget {
  const TransferForm({super.key, this.transfer, this.initialFromTreasuryId});

  /// التحويل اللي بيتعدّل، و`null` في الجديد.
  final TreasuryTransfer? transfer;
  final int? initialFromTreasuryId;

  @override
  State<TransferForm> createState() => _TransferFormState();
}

class _TransferFormState extends State<TransferForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount;
  late final TextEditingController _notes;
  int? _fromId;
  int? _toId;
  late DateTime _date;
  bool _sameError = false;

  bool get _isEdit => widget.transfer != null;

  @override
  void initState() {
    super.initState();
    final t = widget.transfer;
    _amount = TextEditingController(text: AppFormat.editable(t?.amount));
    _notes = TextEditingController(text: t?.notes ?? '');
    _fromId = t?.fromTreasuryId ?? widget.initialFromTreasuryId;
    _toId = t?.toTreasuryId;
    _date = t?.transferDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _onFromChanged(int? id) => setState(() {
    _fromId = id;
    // "إلى" مينفعش تبقى نفس "من".
    if (_toId == id) _toId = null;
    _sameError = false;
  });

  void _swap() => setState(() {
    final from = _fromId;
    _fromId = _toId;
    _toId = from;
    _sameError = false;
  });

  String? _validateAmount(String? text) {
    final value = AppFormat.parseNumber(text);
    if (value == null) return 'common.required_field'.tr();
    if (value <= 0) return 'treasury_common.amount_positive'.tr();
    return null;
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (_fromId == _toId) {
      setState(() => _sameError = true);
      return;
    }

    final request = TreasuryTransferRequest(
      fromTreasuryId: _fromId!,
      toTreasuryId: _toId!,
      amount: AppFormat.parseNumber(_amount.text)!,
      transferDate: _date,
      notes: _notes.text,
    );
    final transfer = widget.transfer;
    context.read<TreasuryActionsBloc>().add(
      RunTreasuryActionEvent(
        transfer == null
            ? CreateTransferAction(request)
            : UpdateTransferAction(transfer.id, request),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final transfer = widget.transfer;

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
                title: (_isEdit ? 'transfers.edit' : 'transfers.new').tr(),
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
                        TreasuryPickerField(
                          label: 'transfers.from',
                          selectedId: _fromId,
                          autoSelectSingle: false,
                          outgoing: AppFormat.parseNumber(_amount.text) ?? 0,
                          // في التعديل المبلغ القديم بيرجع للمصدر الأول.
                          refund: transfer == null
                              ? null
                              : (transfer.fromTreasuryId, transfer.amount),
                          onChanged: _onFromChanged,
                        ),
                        _SwapButton(onPressed: _swap),
                        TreasuryPickerField(
                          label: 'transfers.to',
                          selectedId: _toId,
                          excludeId: _fromId,
                          autoSelectSingle: false,
                          onChanged: (id) => setState(() {
                            _toId = id;
                            _sameError = false;
                          }),
                        ),
                        if (_sameError)
                          Text(
                            'transfers.same_treasury'.tr(),
                            style: AppTextTheme.caption.copyWith(
                              color: AppColors.error,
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
                          label: 'transfers.date',
                          value: _date,
                          required: true,
                          onChanged: (d) => setState(() => _date = d),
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

/// زرار ⇅ بين "من" و"إلى".
class _SwapButton extends StatelessWidget {
  const _SwapButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: IconButton.filledTonal(
        tooltip: 'transfers.swap'.tr(),
        onPressed: onPressed,
        icon: Icon(Icons.swap_vert_rounded, size: 22.sp),
      ),
    );
  }
}
