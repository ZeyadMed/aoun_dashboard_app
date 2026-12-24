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
import '../../../suppliers/presentation/shared/sheet_error_text.dart';
import '../../models/sub_account_model.dart';
import '../../models/sub_account_transfer_model.dart';
import 'logic/sub_account_transfer_form_bloc.dart';
import 'sub_account_picker_sheet.dart';
import 'sub_account_widgets.dart';

/// طرف في التحويل. [balance] = `null` لو مش معروف (تعديل تحويل قبل ما
/// المستخدم يختار الحساب من جديد).
class _Party {
  const _Party(this.id, this.name, this.balance);

  _Party.of(SubAccount a) : this(a.id, a.name, a.balance);

  final int id;
  final String name;
  final num? balance;
}

/// فورم التحويل: من حساب ⇅ إلى حساب (بحث وجنب كل حساب رصيده)، والمبلغ،
/// والتاريخ، والملاحظات، و Preview لايف للرصيدين.
class SubAccountTransferForm extends StatefulWidget {
  const SubAccountTransferForm({super.key, this.source, this.transfer});

  /// المصدر متحدد مسبقاً (من كشف حساب).
  final SubAccount? source;
  final SubAccountTransfer? transfer;

  @override
  State<SubAccountTransferForm> createState() => _SubAccountTransferFormState();
}

class _SubAccountTransferFormState extends State<SubAccountTransferForm> {
  static const int _notesMax = 1000;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount;
  late final TextEditingController _notes;
  _Party? _from;
  _Party? _to;
  late DateTime _date;

  bool get _isEdit => widget.transfer != null;

  num get _value => AppFormat.parseNumber(_amount.text) ?? 0;

  @override
  void initState() {
    super.initState();
    final t = widget.transfer;
    final source = widget.source;
    if (t != null) {
      _from = _Party(t.fromSubAccountId, t.fromSubAccountName, null);
      _to = _Party(t.toSubAccountId, t.toSubAccountName, null);
    } else if (source != null) {
      _from = _Party.of(source);
    }
    _amount = TextEditingController(text: AppFormat.editable(t?.amount));
    _notes = TextEditingController(text: t?.notes ?? '');
    _date = t?.transferDate ?? DateTime.now();
  }

  @override
  void dispose() {
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  /// رصيد الحساب من غير أثر التحويل القديم (في التعديل).
  num? _baseBalance(_Party party) {
    final balance = party.balance;
    if (balance == null) return null;
    final old = widget.transfer;
    if (old == null) return balance;
    var base = balance;
    if (old.fromSubAccountId == party.id) base += old.amount;
    if (old.toSubAccountId == party.id) base -= old.amount;
    return base;
  }

  Future<void> _pick({required bool from}) async {
    final picked = await SubAccountPickerSheet.show(
      context,
      title: (from ? 'sub_accounts.from_account' : 'sub_accounts.to_account')
          .tr(),
      selectedId: (from ? _from : _to)?.id,
      // المصدر المختار بيختفي من اختيارات الهدف.
      excludeId: from ? null : _from?.id,
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (from) {
        _from = _Party.of(picked);
        if (_to?.id == picked.id) _to = null;
      } else {
        _to = _Party.of(picked);
      }
    });
  }

  void _swap() => setState(() {
    final from = _from;
    _from = _to;
    _to = from;
  });

  String? _validateAmount(String? text) {
    final value = AppFormat.parseNumber(text);
    if (value == null) return 'common.required_field'.tr();
    if (value <= 0) return 'treasury_common.amount_positive'.tr();
    return null;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final from = _from!;
    final to = _to!;

    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'sub_accounts.transfer_confirm_title'.tr(),
      message: 'sub_accounts.transfer_confirm_body'.tr(
        namedArgs: {
          'amount': AppFormat.money(_value),
          'from': from.name,
          'to': to.name,
        },
      ),
      confirmLabel: 'common.confirm'.tr(),
      color: AppColors.mainAppColor,
    );
    if (!confirmed || !mounted) return;

    context.read<SubAccountTransferFormBloc>().add(
      SaveSubAccountTransferEvent(
        SubAccountTransferRequest(
          fromSubAccountId: from.id,
          toSubAccountId: to.id,
          amount: _value,
          transferDate: _date,
          notes: _notes.text,
        ),
        transferId: widget.transfer?.id,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<
      SubAccountTransferFormBloc,
      SubAccountTransferFormState
    >(
      listenWhen: (p, c) => p.status != c.status,
      listener: (context, state) {
        if (state.status == Status.success) {
          Navigator.of(context).pop(state.data ?? '');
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
                AppSheetHeader(
                  title:
                      (_isEdit
                              ? 'sub_accounts.transfer_edit_title'
                              : 'sub_accounts.transfer_add_title')
                          .tr(),
                ),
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
                          _AccountField(
                            label: 'sub_accounts.from_account',
                            party: _from,
                            icon: Icons.call_made_rounded,
                            onTap: () => _pick(from: true),
                          ),
                          Center(
                            child: IconButton.filledTonal(
                              tooltip: 'sub_accounts.swap'.tr(),
                              onPressed: _swap,
                              icon: Icon(Icons.swap_vert_rounded, size: 22.sp),
                            ),
                          ),
                          _AccountField(
                            label: 'sub_accounts.to_account',
                            party: _to,
                            icon: Icons.call_received_rounded,
                            onTap: () => _pick(from: false),
                            validator: () => _to != null && _to!.id == _from?.id
                                ? 'sub_accounts.same_account'.tr()
                                : null,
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
                            label: 'sub_accounts.transfer_date',
                            value: _date,
                            onChanged: (d) => setState(() => _date = d),
                          ),
                          AppFormField(
                            label: 'treasury_common.notes',
                            controller: _notes,
                            maxLines: 2,
                            prefixIcon: Icons.notes_outlined,
                            validator: (text) =>
                                (text?.trim().length ?? 0) > _notesMax
                                ? 'sub_accounts.notes_max'.tr()
                                : null,
                          ),
                          if (_from != null && _to != null && _value > 0)
                            _TransferPreview(
                              lines: [
                                _line(_from!, -_value),
                                _line(_to!, _value),
                              ],
                            ),
                          const SheetErrorText<
                            SubAccountTransferFormBloc,
                            SubAccountTransferFormState
                          >(),
                          BlocBuilder<
                            SubAccountTransferFormBloc,
                            SubAccountTransferFormState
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

  /// "مكتب الشحن: -2,500 ← -5,500"، أو "مكتب الشحن: -3,000" لو الرصيد
  /// مش معروف.
  (String, num?) _line(_Party party, num delta) {
    final base = _baseBalance(party);
    if (base == null) {
      final sign = delta > 0 ? '+' : '';
      return ('${party.name}: $sign${AppFormat.number(delta)}', null);
    }
    final after = base + delta;
    return (
      '${party.name}: ${AppFormat.number(base)} ← ${AppFormat.number(after)}',
      after,
    );
  }
}

/// اختيار حساب جوه `Form` (مطلوب).
class _AccountField extends StatelessWidget {
  const _AccountField({
    required this.label,
    required this.party,
    required this.icon,
    required this.onTap,
    this.validator,
  });

  /// مفتاح ترجمة.
  final String label;
  final _Party? party;
  final IconData icon;
  final VoidCallback onTap;
  final String? Function()? validator;

  @override
  Widget build(BuildContext context) {
    final party = this.party;
    final balance = party?.balance;
    return FormField<int>(
      key: ValueKey('$label-${party?.id}'),
      initialValue: party?.id,
      validator: (id) =>
          id == null ? 'common.required_field'.tr() : validator?.call(),
      builder: (field) => PickerFieldBox(
        label: label.tr(),
        value: party?.name,
        hint: 'sub_accounts.choose_account'.tr(),
        icon: icon,
        required: true,
        errorText: field.errorText,
        helperText: balance == null
            ? null
            : '${'sub_accounts.balance'.tr()}: ${AppFormat.money(balance)}',
        onTap: onTap,
      ),
    );
  }
}

/// سطر لكل حساب، ولون الرصيد بعد التحويل.
class _TransferPreview extends StatelessWidget {
  const _TransferPreview({required this.lines});

  final List<(String, num?)> lines;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.bgTertiary,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4.h,
        children: [
          for (final (text, after) in lines)
            Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.body2.copyWith(
                fontWeight: FontWeight.w600,
                color: after == null
                    ? AppColors.textPrimary
                    : subAccountBalanceColor(after),
              ),
            ),
        ],
      ),
    );
  }
}
