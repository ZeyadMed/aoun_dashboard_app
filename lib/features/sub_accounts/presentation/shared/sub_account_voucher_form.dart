import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/enum/app_enums.dart';
import '../../../../core/enum/status.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/helpers/helpers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../contracts/presentation/shared/logic/contract_lookups_bloc.dart';
import '../../../contracts/presentation/shared/picker_fields.dart';
import '../../../representatives/presentation/shared/commission_treasury_field.dart';
import '../../../suppliers/presentation/shared/sheet_error_text.dart';
import '../../models/sub_account_model.dart';
import '../../models/sub_account_voucher_model.dart';
import 'logic/sub_account_voucher_bloc.dart';
import 'sub_account_widgets.dart';

/// فورم السند: النوع (وتحته شرح)، والخزنة (وجنبها رصيدها)، والمبلغ،
/// والتاريخ، والملاحظات، و Preview لرصيد الحساب بعد العملية.
///
/// - الصرف: لو المبلغ أكبر من رصيد الخزنة بيظهر تحذير أصفر (مش منع).
/// - التوريد: Chip "تسوية الرصيد كله" لو رصيد الحساب موجب.
/// - التعديل: كل الحقول بتتبعت بقيمها الحالية (`notes` بتحل محل القديمة).
class SubAccountVoucherForm extends StatefulWidget {
  const SubAccountVoucherForm({
    super.key,
    required this.account,
    required this.initialType,
    this.voucher,
  });

  final SubAccount account;
  final VoucherType initialType;
  final SubAccountVoucher? voucher;

  @override
  State<SubAccountVoucherForm> createState() => _SubAccountVoucherFormState();
}

class _SubAccountVoucherFormState extends State<SubAccountVoucherForm> {
  static const int _notesMax = 1000;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount;
  late final TextEditingController _notes;
  late VoucherType _type;
  int? _treasuryId;
  late DateTime _date;

  bool get _isEdit => widget.voucher != null;

  bool get _isReceipt => _type == VoucherType.receipt;

  num get _value => AppFormat.parseNumber(_amount.text) ?? 0;

  /// رصيد الحساب من غير أثر السند اللي بيتعدّل.
  num get _baseBalance =>
      widget.account.balance - (widget.voucher?.signedAmount ?? 0);

  num get _balanceAfter => _baseBalance + (_isReceipt ? _value : -_value);

  @override
  void initState() {
    super.initState();
    final v = widget.voucher;
    _type = widget.initialType == VoucherType.unknown
        ? VoucherType.receipt
        : widget.initialType;
    _amount = TextEditingController(text: AppFormat.editable(v?.amount));
    _notes = TextEditingController(text: v?.notes ?? '');
    _treasuryId = v?.treasuryId;
    _date = v?.date ?? DateTime.now();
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

  String? _validateNotes(String? text) => (text?.trim().length ?? 0) > _notesMax
      ? 'sub_accounts.notes_max'.tr()
      : null;

  void _setAmount(num value) => setState(
    () => _amount.text = AppFormat.editable(AppFormat.round2(value)),
  );

  String _treasuryName() {
    final treasuries =
        context.read<ContractLookupsBloc>().state.data?.treasuries ?? const [];
    for (final t in treasuries) {
      if (t.id == _treasuryId) return t.name;
    }
    return widget.voucher?.treasuryName ?? '';
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final amount = _value;
    final args = {
      'amount': AppFormat.money(amount),
      'treasury': _treasuryName(),
      'name': widget.account.name,
    };
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'sub_accounts.voucher_confirm_title'.tr(),
      message:
          (_isReceipt
                  ? 'sub_accounts.voucher_confirm_disburse'
                  : 'sub_accounts.voucher_confirm_collect')
              .tr(namedArgs: args),
      confirmLabel: 'common.confirm'.tr(),
      color: AppColors.mainAppColor,
    );
    if (!confirmed || !mounted) return;

    context.read<SubAccountVoucherBloc>().add(
      SaveSubAccountVoucherEvent(
        widget.account.id,
        SubAccountVoucherRequest(
          treasuryId: _treasuryId!,
          type: _type,
          amount: amount,
          date: _date,
          notes: _notes.text,
        ),
        voucherId: widget.voucher?.id,
      ),
    );
  }

  String get _title {
    final name = {'name': widget.account.name};
    if (_isEdit) return 'sub_accounts.voucher_edit_title'.tr(namedArgs: name);
    return (_isReceipt
            ? 'sub_accounts.voucher_title_disburse'
            : 'sub_accounts.voucher_title_collect')
        .tr(namedArgs: name);
  }

  @override
  Widget build(BuildContext context) {
    final old = widget.voucher;
    // في التعديل أثر السند القديم بيتلغي من خزنته الأول.
    final refund = old == null ? 0 : (old.isReceipt ? old.amount : -old.amount);
    final settle = _baseBalance;

    return BlocListener<SubAccountVoucherBloc, SubAccountVoucherState>(
      listenWhen: (p, c) => p.status != c.status,
      listener: (context, state) {
        final saved = state.data;
        if (state.status == Status.success && saved != null) {
          Navigator.of(context).pop(saved);
        }
      },
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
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
                AppSheetHeader(title: _title),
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
                          _TypeSelector(
                            value: _type,
                            onChanged: (t) => setState(() => _type = t),
                          ),
                          SubAccountInfoLine(
                            icon: _isReceipt
                                ? Icons.north_rounded
                                : Icons.south_rounded,
                            text:
                                (_isReceipt
                                        ? 'sub_accounts.voucher_disburse_hint'
                                        : 'sub_accounts.voucher_collect_hint')
                                    .tr(),
                            color: _isReceipt
                                ? AppColors.success
                                : AppColors.orange,
                          ),
                          CommissionTreasuryField(
                            label: 'treasury_common.treasury',
                            selectedId: _treasuryId,
                            // الصرف بس اللي بيخصم من الخزنة.
                            amount: _isReceipt ? _value : 0,
                            refundTreasuryId: old?.treasuryId,
                            refundAmount: refund,
                            onChanged: (id) => setState(() => _treasuryId = id),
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
                          if (!_isReceipt && settle > 0)
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: ActionChip(
                                avatar: Icon(
                                  Icons.done_all_rounded,
                                  size: 16.sp,
                                  color: AppColors.mainAppColor,
                                ),
                                label: Text(
                                  'sub_accounts.settle_all'.tr(
                                    namedArgs: {
                                      'amount': AppFormat.number(settle),
                                    },
                                  ),
                                  style: AppTextTheme.caption,
                                ),
                                onPressed: () => _setAmount(settle),
                              ),
                            ),
                          DatePickerField(
                            label: 'treasury_common.date',
                            value: _date,
                            onChanged: (d) => setState(() => _date = d),
                          ),
                          AppFormField(
                            label: 'treasury_common.notes',
                            controller: _notes,
                            maxLines: 2,
                            validator: _validateNotes,
                            prefixIcon: Icons.notes_outlined,
                          ),
                          _BalancePreview(after: _balanceAfter),
                          const SheetErrorText<
                            SubAccountVoucherBloc,
                            SubAccountVoucherState
                          >(),
                          BlocBuilder<
                            SubAccountVoucherBloc,
                            SubAccountVoucherState
                          >(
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

/// صرف للحساب ⬆️ / توريد ⬇️.
class _TypeSelector extends StatelessWidget {
  const _TypeSelector({required this.value, required this.onChanged});

  final VoucherType value;
  final ValueChanged<VoucherType> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppFieldLabel(label: 'sub_accounts.voucher_type'.tr(), required: true),
        SizedBox(height: 6.h),
        SegmentedButton<VoucherType>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(
              value: VoucherType.receipt,
              icon: Icon(Icons.north_rounded, size: 18.sp),
              label: Text(
                'sub_accounts.voucher_disburse'.tr(),
                style: AppTextTheme.body2,
              ),
            ),
            ButtonSegment(
              value: VoucherType.payment,
              icon: Icon(Icons.south_rounded, size: 18.sp),
              label: Text(
                'sub_accounts.voucher_collect'.tr(),
                style: AppTextTheme.body2,
              ),
            ),
          ],
          selected: {value},
          onSelectionChanged: (s) => onChanged(s.first),
        ),
      ],
    );
  }
}

/// "رصيد الحساب بعد العملية: X" بلون الرصيد.
class _BalancePreview extends StatelessWidget {
  const _BalancePreview({required this.after});

  final num after;

  @override
  Widget build(BuildContext context) {
    final color = subAccountBalanceColor(after);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.bgTertiary,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.account_balance_wallet_outlined,
            size: 18.sp,
            color: color,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              'sub_accounts.balance_preview'.tr(
                namedArgs: {'amount': AppFormat.money(after)},
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.body2.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
