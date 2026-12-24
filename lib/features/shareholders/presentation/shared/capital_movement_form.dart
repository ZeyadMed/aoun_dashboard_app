import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/enum/status.dart';
import '../../../../core/helpers/helpers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../contracts/presentation/shared/picker_fields.dart';
import '../../../suppliers/presentation/shared/sheet_error_text.dart';
import '../../models/capital_transaction_model.dart';
import '../../models/shareholder_model.dart';
import '../../models/statement_models.dart';
import 'capital_movement_sheet.dart';
import 'capital_treasury_field.dart';
import 'classification_field.dart';
import 'logic/shareholder_actions_bloc.dart';
import 'notice_banner.dart';
import 'sheet_frame.dart';

/// فورم الإيداع/السحب: النوع (SegmentedButton)، والمبلغ (وفي سحب المساهم
/// "المتاح" و Chip "الكل")، والخزنة، والتاريخ، والتصنيف، والملاحظات.
///
/// [shareholder] = `null` → رصيد الشركة.
class CapitalMovementForm extends StatefulWidget {
  const CapitalMovementForm({super.key, this.shareholder, this.initial});

  final Shareholder? shareholder;

  /// الحركة اللي بتتعدّل، و`null` في الجديد.
  final CapitalMovementInitial? initial;

  @override
  State<CapitalMovementForm> createState() => _CapitalMovementFormState();
}

class _CapitalMovementFormState extends State<CapitalMovementForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount;
  late final TextEditingController _notes;
  late CapitalMovementType _type;
  int? _treasuryId;
  late DateTime _date;
  int? _classificationId;

  bool get _isCompany => widget.shareholder == null;
  bool get _isEdit => widget.initial != null;

  /// التحويل القديم مش بيحفظ التصنيف.
  bool get _showClassification =>
      widget.initial?.source != CompanyEntrySource.transfer;

  /// أقصى سحب: رأس المال، وفي التعديل من غير أثر الحركة القديمة.
  num? get _available {
    final shareholder = widget.shareholder;
    if (shareholder == null) return null;
    final initial = widget.initial;
    var base = shareholder.contributedAmount;
    if (initial != null) {
      base += initial.type.isDeposit ? -initial.amount : initial.amount;
    }
    return base < 0 ? 0 : base;
  }

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _type = initial?.type ?? CapitalMovementType.receipt;
    _amount = TextEditingController(text: AppFormat.editable(initial?.amount));
    _notes = TextEditingController(text: initial?.notes ?? '');
    _treasuryId = initial?.treasuryId ?? widget.shareholder?.capitalTreasuryId;
    if (_treasuryId == 0) _treasuryId = null;
    _date = initial?.date ?? DateTime.now();
    _classificationId = initial?.classificationId;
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
    if (value <= 0) return 'shareholders.amount_positive'.tr();
    final available = _available;
    if (_type == CapitalMovementType.payment &&
        available != null &&
        value > available) {
      return 'shareholders.withdraw_exceeds'.tr(
        namedArgs: {'max': AppFormat.money(available)},
      );
    }
    return null;
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final request = CapitalMovementRequest(
      type: _type,
      amount: AppFormat.parseNumber(_amount.text)!,
      treasuryId: _treasuryId,
      date: _date,
      notes: _notes.text,
      classificationId: _showClassification ? _classificationId : null,
    );
    final initial = widget.initial;
    final shareholder = widget.shareholder;
    context.read<ShareholderActionsBloc>().add(
      shareholder == null
          ? SaveCompanyTransactionEvent(
              request,
              transactionId: initial?.id,
              source: initial?.source ?? CompanyEntrySource.voucher,
            )
          : SaveCapitalTransactionEvent(
              shareholder.id,
              request,
              transactionId: initial?.id,
            ),
    );
  }

  String get _title {
    if (_isCompany) {
      return (_isEdit
              ? 'shareholders.edit_company_movement'
              : 'shareholders.company_movement')
          .tr();
    }
    return (_isEdit
            ? 'shareholders.edit_capital_movement'
            : 'shareholders.capital_movement')
        .tr();
  }

  @override
  Widget build(BuildContext context) {
    final available = _available;
    final showAvailable =
        _type == CapitalMovementType.payment && available != null;

    return SheetFrame(
      formKey: _formKey,
      title: _title,
      subtitle: widget.shareholder?.name,
      children: [
        if (_isCompany)
          NoticeBanner.warning(
            text: 'shareholders.company_movement_warning'.tr(),
          ),
        SegmentedButton<CapitalMovementType>(
          segments: [
            ButtonSegment(
              value: CapitalMovementType.receipt,
              icon: Icon(Icons.arrow_downward_rounded, size: 18.sp),
              label: Text('shareholders.deposit'.tr()),
            ),
            ButtonSegment(
              value: CapitalMovementType.payment,
              icon: Icon(Icons.arrow_upward_rounded, size: 18.sp),
              label: Text('shareholders.withdraw'.tr()),
            ),
          ],
          selected: {_type},
          showSelectedIcon: false,
          onSelectionChanged: (s) {
            setState(() => _type = s.first);
            // المتاح بيتغيّر، فالرسالة القديمة لازم تتراجع.
            _formKey.currentState?.validate();
          },
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppFormField(
              label: 'shareholders.amount',
              controller: _amount,
              required: true,
              validator: _validateAmount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: AppInputFormatters.decimal(),
              prefixIcon: Icons.payments_outlined,
            ),
            if (showAvailable) ...[
              SizedBox(height: 6.h),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'shareholders.available'.tr(
                        namedArgs: {'amount': AppFormat.money(available)},
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.caption.copyWith(
                        color: AppColors.mainAppColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (available > 0)
                    ActionChip(
                      label: Text(
                        'common.all'.tr(),
                        style: AppTextTheme.caption,
                      ),
                      onPressed: () => setState(
                        () => _amount.text = AppFormat.editable(available),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
        CapitalTreasuryField(
          selectedId: _treasuryId,
          // في تعديل حركة الشركة الخزنة اختيارية.
          required: !(_isCompany && _isEdit),
          helperText: _isCompany
              ? null
              : 'shareholders.treasury_default_hint'.tr(),
          onChanged: (id) => setState(() => _treasuryId = id),
        ),
        DatePickerField(
          label: 'shareholders.date',
          value: _date,
          required: true,
          onChanged: (d) => setState(() => _date = d),
        ),
        if (_showClassification)
          ClassificationField(
            selectedId: _classificationId,
            fallbackName: widget.initial?.classificationName,
            onChanged: (id) => setState(() => _classificationId = id),
          ),
        AppFormField(
          label: 'shareholders.notes',
          controller: _notes,
          maxLines: 2,
          prefixIcon: Icons.notes_outlined,
        ),
        const SheetErrorText<ShareholderActionsBloc, ShareholderActionsState>(),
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
    );
  }
}
