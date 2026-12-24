import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/enum/status.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/helpers/helpers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../contracts/presentation/shared/picker_fields.dart';
import '../../models/commission_payout_model.dart';
import 'commission_treasury_field.dart';
import 'logic/commission_payout_actions_bloc.dart';

/// محتوى شيت صرف العمولة: المستحق فوق، والمبلغ (واختصارات "كل المستحق"
/// و"50%")، والخزنة، والتاريخ، والملاحظات، وتأكيد قبل الحفظ.
class CommissionPayoutForm extends StatefulWidget {
  const CommissionPayoutForm({
    super.key,
    required this.representativeId,
    required this.representativeName,
    this.outstanding,
    this.payout,
  });

  final int representativeId;
  final String representativeName;
  final num? outstanding;

  /// السند اللي بيتعدّل، و`null` في الصرف الجديد.
  final CommissionPayout? payout;

  @override
  State<CommissionPayoutForm> createState() => _CommissionPayoutFormState();
}

class _CommissionPayoutFormState extends State<CommissionPayoutForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount;
  late final TextEditingController _notes;
  int? _treasuryId;
  late DateTime _date;

  bool get _isEdit => widget.payout != null;

  /// الحد الأقصى: المستحق، وفي التعديل + مبلغ السند نفسه. `null` لو المستحق
  /// مش معروف (السيرفر بيتأكد).
  num? get _max {
    final outstanding = widget.outstanding;
    if (outstanding == null) return null;
    return outstanding + (widget.payout?.amount ?? 0);
  }

  @override
  void initState() {
    super.initState();
    final payout = widget.payout;
    _amount = TextEditingController(text: AppFormat.editable(payout?.amount));
    _notes = TextEditingController(text: payout?.notes ?? '');
    _treasuryId = payout?.treasuryId;
    _date = payout?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _setAmount(num value) =>
      setState(() => _amount.text = AppFormat.editable(AppFormat.round2(value)));

  String? _validateAmount(String? text) {
    final value = AppFormat.parseNumber(text);
    if (value == null) return 'common.required_field'.tr();
    if (value <= 0) return 'representatives.amount_positive'.tr();
    final max = _max;
    if (max != null && value > max) {
      return 'representatives.amount_exceeds'.tr(
        namedArgs: {'max': AppFormat.number(max)},
      );
    }
    return null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final amount = AppFormat.parseNumber(_amount.text)!;
    final confirmed = await AppConfirmDialog.show(
      context,
      title: (_isEdit
              ? 'representatives.payout_edit_confirm_title'
              : 'representatives.payout_confirm_title')
          .tr(),
      message: 'representatives.payout_confirm_body'.tr(
        namedArgs: {
          'amount': AppFormat.money(amount),
          'name': widget.representativeName,
        },
      ),
      confirmLabel: 'common.confirm'.tr(),
      color: AppColors.mainAppColor,
    );
    if (!confirmed || !mounted) return;

    final request = CommissionPayoutRequest(
      amount: amount,
      treasuryId: _treasuryId!,
      date: _date,
      notes: _notes.text,
    );
    final bloc = context.read<CommissionPayoutActionsBloc>();
    final payout = widget.payout;
    bloc.add(
      payout == null
          ? PayCommissionEvent(widget.representativeId, request)
          : UpdateCommissionPayoutEvent(
              widget.representativeId,
              voucherId: payout.id,
              request: request,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final max = _max;
    final outstanding = widget.outstanding;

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
                title: (_isEdit
                        ? 'representatives.edit_payout'
                        : 'representatives.pay_commission')
                    .tr(),
                subtitle: widget.representativeName,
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
                        if (outstanding != null)
                          _OutstandingBanner(amount: outstanding),
                        AppFormField(
                          label: 'representatives.amount',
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
                        if (max != null && max > 0)
                          Wrap(
                            spacing: 8.w,
                            children: [
                              ActionChip(
                                label: Text(
                                  'representatives.all_outstanding'.tr(),
                                  style: AppTextTheme.caption,
                                ),
                                onPressed: () => _setAmount(max),
                              ),
                              ActionChip(
                                label: Text('50%', style: AppTextTheme.caption),
                                onPressed: () => _setAmount(max / 2),
                              ),
                            ],
                          ),
                        CommissionTreasuryField(
                          selectedId: _treasuryId,
                          amount: AppFormat.parseNumber(_amount.text) ?? 0,
                          // في التعديل المبلغ القديم بيرجع للخزنة الأول.
                          refundTreasuryId: widget.payout?.treasuryId,
                          refundAmount: widget.payout?.amount ?? 0,
                          onChanged: (id) => setState(() => _treasuryId = id),
                        ),
                        DatePickerField(
                          label: 'representatives.payout_date',
                          value: _date,
                          lastDate: DateTime.now(),
                          onChanged: (d) => setState(() => _date = d),
                        ),
                        AppFormField(
                          label: 'representatives.notes',
                          controller: _notes,
                          maxLines: 2,
                          prefixIcon: Icons.notes_outlined,
                        ),
                        const _ErrorText(),
                        BlocBuilder<CommissionPayoutActionsBloc,
                            CommissionPayoutActionsState>(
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
    );
  }
}

/// "المستحق: 1,200 ج.م".
class _OutstandingBanner extends StatelessWidget {
  const _OutstandingBanner({required this.amount});

  final num amount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.mainLight,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        children: [
          Icon(Icons.savings_outlined, size: 18.sp, color: AppColors.mainAppColor),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              'representatives.outstanding_label'.tr(
                namedArgs: {'amount': AppFormat.money(amount)},
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.body2.copyWith(
                color: AppColors.mainAppColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// رسالة السيرفر لو الحفظ فشل ("المبلغ (1500) يتجاوز العمولة المستحقة (1200).").
class _ErrorText extends StatelessWidget {
  const _ErrorText();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CommissionPayoutActionsBloc,
        CommissionPayoutActionsState>(
      buildWhen: (p, c) => p.status != c.status,
      builder: (context, state) {
        if (state.status != Status.failure) return const SizedBox.shrink();
        return Text(
          state.errorMessage ?? 'common.error'.tr(),
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.caption.copyWith(color: AppColors.error),
        );
      },
    );
  }
}
