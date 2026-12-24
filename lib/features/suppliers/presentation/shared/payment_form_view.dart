import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/bloc/paginated_bloc/exports.dart';
import '../../../../core/enum/status.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/helpers/helpers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../contracts/presentation/shared/picker_fields.dart';
import '../../../representatives/presentation/shared/commission_treasury_field.dart';
import '../../models/purchase_invoice_request.dart';
import 'payment_outstanding_banner.dart';
import 'sheet_error_text.dart';

/// القيم الأولية في تعديل دفعة.
class PaymentFormInitial {
  const PaymentFormInitial({
    required this.amount,
    this.treasuryId,
    this.date,
    this.notes,
  });

  final num amount;
  final int? treasuryId;
  final DateTime? date;
  final String? notes;
}

/// فورم دفعة للمورد جوه BottomSheet — بيستخدمه "دفع للمورد" (الدفعة
/// المباشرة) و"تسجيل دفعة" على فاتورة.
///
/// المبلغ (واختصاراته)، والخزنة، والتاريخ، والملاحظات، وسطر توضيحي
/// ([previewBuilder])، وديالوج تأكيد قبل الحفظ. [B] هو الـ bloc اللي
/// بيحفظ (حالة التحميل والخطأ بتتقري منه).
class PaymentFormView<B extends StateStreamable<S>, S extends BaseState<Object?>>
    extends StatefulWidget {
  const PaymentFormView({
    super.key,
    required this.title,
    required this.subtitle,
    required this.max,
    required this.confirmTitle,
    required this.confirmMessage,
    required this.onSubmit,
    this.initial,
    this.quickAmounts = const [],
    this.previewBuilder,
    this.hint,
  });

  /// نصوص مترجمة جاهزة.
  final String title;
  final String subtitle;

  /// أقصى مبلغ (المستحق، وفي التعديل + مبلغ الدفعة نفسها).
  final num max;
  final String confirmTitle;
  final String Function(num amount) confirmMessage;
  final ValueChanged<SupplierPaymentRequest> onSubmit;
  final PaymentFormInitial? initial;

  /// Chips اختصارات المبلغ: (النص، القيمة). القيم الأكبر من [max] بتتخفي.
  final List<(String, num)> quickAmounts;

  /// سطر بيتحدّث مع المبلغ ("المتبقي بعد الدفع: X").
  final String Function(num amount)? previewBuilder;

  /// ملاحظة ثابتة تحت الفورم.
  final String? hint;

  @override
  State<PaymentFormView<B, S>> createState() => _PaymentFormViewState<B, S>();
}

class _PaymentFormViewState<B extends StateStreamable<S>,
    S extends BaseState<Object?>> extends State<PaymentFormView<B, S>> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount;
  late final TextEditingController _notes;
  int? _treasuryId;
  late DateTime _date;

  num get _value => AppFormat.parseNumber(_amount.text) ?? 0;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _amount = TextEditingController(text: AppFormat.editable(initial?.amount));
    _notes = TextEditingController(text: initial?.notes ?? '');
    _treasuryId = initial?.treasuryId;
    _date = initial?.date ?? DateTime.now();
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
    if (value <= 0) return 'treasury_common.amount_positive'.tr();
    if (value > widget.max) {
      return 'suppliers.amount_exceeds'.tr(
        namedArgs: {'max': AppFormat.money(widget.max)},
      );
    }
    return null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final amount = _value;
    final confirmed = await AppConfirmDialog.show(
      context,
      title: widget.confirmTitle,
      message: widget.confirmMessage(amount),
      confirmLabel: 'common.confirm'.tr(),
      color: AppColors.mainAppColor,
    );
    if (!confirmed || !mounted) return;

    widget.onSubmit(
      SupplierPaymentRequest(
        treasuryId: _treasuryId!,
        amount: amount,
        paymentDate: _date,
        notes: _notes.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final quick = widget.quickAmounts
        .where((q) => q.$2 > 0 && q.$2 <= widget.max)
        .toList();
    final preview = widget.previewBuilder;
    final hint = widget.hint;

    return Padding(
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
              AppSheetHeader(title: widget.title, subtitle: widget.subtitle),
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsetsDirectional.fromSTEB(16.w, 0, 16.w, 16.h),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 14.h,
                      children: [
                        PaymentOutstandingBanner(amount: widget.max),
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
                        if (quick.isNotEmpty)
                          Wrap(
                            spacing: 8.w,
                            runSpacing: 4.h,
                            children: [
                              for (final (label, value) in quick)
                                ActionChip(
                                  label: Text(label, style: AppTextTheme.caption),
                                  onPressed: () => _setAmount(value),
                                ),
                            ],
                          ),
                        CommissionTreasuryField(
                          label: 'treasury_common.treasury',
                          selectedId: _treasuryId,
                          amount: _value,
                          // في التعديل المبلغ القديم بيرجع لخزنته الأول.
                          refundTreasuryId: widget.initial?.treasuryId,
                          refundAmount: widget.initial?.amount ?? 0,
                          onChanged: (id) => setState(() => _treasuryId = id),
                        ),
                        DatePickerField(
                          label: 'suppliers.payment_date',
                          value: _date,
                          lastDate: DateTime.now(),
                          onChanged: (d) => setState(() => _date = d),
                        ),
                        AppFormField(
                          label: 'treasury_common.notes',
                          controller: _notes,
                          maxLines: 2,
                          prefixIcon: Icons.notes_outlined,
                        ),
                        if (preview != null && _value > 0)
                          _InfoLine(
                            icon: Icons.auto_awesome_motion_outlined,
                            text: preview(_value),
                            color: AppColors.info,
                          ),
                        if (hint != null)
                          _InfoLine(
                            icon: Icons.info_outline,
                            text: hint,
                            color: AppColors.warning,
                          ),
                        SheetErrorText<B, S>(),
                        BlocBuilder<B, S>(
                          buildWhen: (p, c) => p.status != c.status,
                          builder: (context, state) => AppSubmitButton(
                            label: 'common.save'.tr(),
                            loading: state.status == Status.loading,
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

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.icon, required this.text, required this.color});

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16.sp, color: color),
        SizedBox(width: 6.w),
        Expanded(
          child: Text(
            text,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}
