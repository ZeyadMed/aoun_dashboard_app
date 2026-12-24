import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/contract_details_model.dart';
import '../../../../../models/installment_payment_models.dart';
import '../../../../../models/lookup_models.dart';
import '../../../../shared/contract_form_validators.dart';
import '../../../../shared/logic/contract_lookups_bloc.dart';
import '../../../../shared/picker_fields.dart';
import '../../data/contract_collect_model_request.dart';
import '../../data/payment_allocator.dart';
import '../logic/contract_collect_bloc.dart';
import 'collect_allocation_preview.dart';
import 'collect_amount_field.dart';
import 'collect_header.dart';
import 'collect_method_chips.dart';

/// فورم التحصيل، أو التعديل لو [payment] موجود (متعبّي بالبيانات الحالية).
///
/// قبل الإرسال بيظهر تأكيد "تحصيل {المبلغ} إلى {الخزنة}؟"، والزرار
/// بيتقفل وقت الإرسال.
class CollectForm extends StatefulWidget {
  const CollectForm({
    super.key,
    required this.details,
    this.payment,
    this.initialAmount,
  });

  final ContractDetails details;

  /// الدفعة اللي بتتعدّل — `null` في التحصيل الجديد.
  final ContractPayment? payment;
  final num? initialAmount;

  @override
  State<CollectForm> createState() => _CollectFormState();
}

class _CollectFormState extends State<CollectForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount;
  late final TextEditingController _notes;

  int? _treasuryId;
  late DateTime _date;
  CollectPaymentMethod _method = CollectPaymentMethod.cash;

  ContractDetails get _details => widget.details;
  ContractPayment? get _payment => widget.payment;
  bool get _isEdit => _payment != null;

  /// الحد الأقصى: الباقي على العقد، وفي التعديل + قيمة الدفعة نفسها.
  num get _maxAmount =>
      _details.summary.totalRemaining + (_payment?.amount ?? 0);

  @override
  void initState() {
    super.initState();
    final payment = _payment;
    _amount = TextEditingController(
      text: AppFormat.editable(payment?.amount ?? widget.initialAmount),
    );
    _notes = TextEditingController(text: payment?.notes ?? '');
    _treasuryId = payment?.treasuryId ??
        _singleTreasury(context.read<ContractLookupsBloc>().state);
    _date = DateUtils.dateOnly(payment?.date ?? DateTime.now());
  }

  @override
  void dispose() {
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  /// لو فيه خزنة واحدة بس متاحة (المندوب غالباً) بتتختار تلقائياً.
  static int? _singleTreasury(ContractLookupsState state) {
    final treasuries = state.data?.treasuries ?? const <TreasuryLookup>[];
    return treasuries.length == 1 ? treasuries.first.id : null;
  }

  String? _validateAmount(String? value) =>
      ContractFormValidators.positive(value) ??
      ContractFormValidators.atMost(
        value,
        _maxAmount,
        'installments.errors.amount_exceeds'.tr(
          namedArgs: {'amount': AppFormat.money(_maxAmount)},
        ),
      );

  AllocationPreview _preview(num amount) {
    final payment = _payment;
    if (payment == null) {
      return PaymentAllocator.forNew(_details.installments, amount);
    }
    return PaymentAllocator.forEdit(
      installments: _details.installments,
      payments: _details.payments,
      voucherId: payment.id,
      amount: amount,
      date: _requestDate(),
    );
  }

  /// التاريخ اللي بيتبعت للسيرفر:
  /// - التحصيل: النهارده → `null` (السيرفر بيحط "دلوقتي")، يوم تاني → اليوم
  ///   ده بالوقت الحالي عشان ترتيب الدفعات في نفس اليوم يفضل صح.
  /// - التعديل: نفس اليوم → `null` (التاريخ يفضل زي ما هو)، يوم تاني →
  ///   اليوم الجديد بنفس وقت الدفعة الأصلي.
  DateTime? _requestDate() {
    final now = DateTime.now();
    final original = _payment?.date;
    final reference = original ?? now;

    if (DateUtils.isSameDay(_date, reference)) return null;

    final time = original ?? now;
    return DateTime(
      _date.year,
      _date.month,
      _date.day,
      time.hour,
      time.minute,
      time.second,
    );
  }

  String _treasuryName() =>
      context
          .read<ContractLookupsBloc>()
          .state
          .data
          ?.nameOf(LookupType.treasuries, _treasuryId) ??
      (_treasuryId == _payment?.treasuryId ? _payment?.treasuryName : null) ??
      'installments.default_treasury'.tr();

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final amount = AppFormat.parseNumber(_amount.text)!;
    final treasuryName = _treasuryName();
    final money = AppFormat.money(amount);

    final confirmed = await AppConfirmDialog.show(
      context,
      title: (_isEdit
              ? 'installments.confirm_edit_title'
              : 'installments.confirm_title')
          .tr(),
      message: (_isEdit
              ? 'installments.confirm_edit_body'
              : 'installments.confirm_body')
          .tr(namedArgs: {'amount': money, 'treasury': treasuryName}),
      confirmLabel: 'common.confirm'.tr(),
      color: AppColors.mainAppColor,
    );
    if (!confirmed || !mounted) return;

    final notes = _notes.text.trim();
    final payment = _payment;

    context.read<ContractCollectBloc>().add(
          SubmitPaymentEvent(
            PaymentDraft(
              request: PaymentRequest(
                contractId: _details.id,
                amount: amount,
                treasuryId: _treasuryId!,
                paymentDate: _requestDate(),
                paymentMethod: _isEdit ? null : _method.label,
                notes: notes.isEmpty ? null : notes,
              ),
              voucherId: payment?.id,
              voucherNumber: payment?.voucherNumber,
              client: _details.client,
              treasuryName: treasuryName,
              remainingAfter: math.max(0, _maxAmount - amount),
            ),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final horizontal = context.contentHorizontalPadding(16.w);

    return BlocListener<ContractLookupsBloc, ContractLookupsState>(
      listenWhen: (previous, current) => previous.data != current.data,
      listener: (context, state) {
        if (_treasuryId != null) return;
        final single = _singleTreasury(state);
        if (single != null) setState(() => _treasuryId = single);
      },
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontal,
                  vertical: 12.h,
                ),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 14.h,
                  children: _fields(),
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(horizontal, 8.h, horizontal, 12.h),
                child: BlocSelector<ContractCollectBloc, ContractCollectState,
                    bool>(
                  selector: (state) => state.status == Status.loading,
                  builder: (context, loading) => AppSubmitButton(
                    label: (_isEdit
                            ? 'installments.save_changes'
                            : 'installments.confirm')
                        .tr(),
                    icon: _isEdit ? Icons.save_outlined : Icons.check_rounded,
                    loading: loading,
                    onPressed: _submit,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _fields() {
    final summary = _details.summary;
    final today = DateUtils.dateOnly(DateTime.now());

    return [
      CollectHeader(details: _details, voucherNumber: _payment?.voucherNumber),
      CollectAmountField(
        controller: _amount,
        validator: _validateAmount,
        quickAmounts: _isEdit
            ? const []
            : CollectQuickAmounts.of(
                nextInstallment: _details.nextInstallment?.amount,
                overdue: summary.overdueAmount,
                totalRemaining: summary.totalRemaining,
              ),
      ),
      CollectAllocationPreview(
        amount: _amount,
        compute: _preview,
        isEdit: _isEdit,
      ),
      LookupPickerField(
        label: 'contracts.treasury',
        type: LookupType.treasuries,
        icon: Icons.account_balance_outlined,
        selectedId: _treasuryId,
        fallbackName: _payment?.treasuryName,
        required: true,
        onSelected: (item) => setState(() => _treasuryId = item?.id),
      ),
      DatePickerField(
        label: 'installments.date',
        value: _date,
        required: true,
        firstDate: _details.contract.dateOfSale,
        lastDate: _date.isAfter(today) ? _date : today,
        onChanged: (date) => setState(() => _date = DateUtils.dateOnly(date)),
      ),
      // طريقة الدفع بتتكتب في ملاحظات السند وقت التحصيل، والتعديل
      // مبياخدهاش.
      if (!_isEdit)
        CollectMethodChips(
          value: _method,
          onChanged: (method) => setState(() => _method = method),
        ),
      AppFormField(
        label: 'contracts.notes',
        controller: _notes,
        maxLines: 3,
      ),
    ];
  }
}
