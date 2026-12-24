import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../contracts/presentation/shared/picker_fields.dart';
import '../../../../../models/finance_entry_model.dart';
import '../../../../shared/logic/treasury_actions_bloc.dart';
import '../../../../shared/treasury_picker_field.dart';
import 'finance_representative_field.dart';

/// محتوى شيت المصروف/الإيراد: المبلغ، والتاريخ، والخزنة، والمندوب (للأدمن
/// بس)، والملاحظات.
class FinanceForm extends StatefulWidget {
  const FinanceForm({super.key, required this.kind, this.entry});

  final FinanceKind kind;

  /// اللي بيتعدّل، و`null` في الإضافة.
  final FinanceEntry? entry;

  @override
  State<FinanceForm> createState() => _FinanceFormState();
}

class _FinanceFormState extends State<FinanceForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount;
  late final TextEditingController _notes;
  late final bool _canAssignRepresentative =
      getIt<PermissionsService>().canAssignFinanceRepresentative;
  int? _treasuryId;
  late DateTime _date;

  /// `0` = الإدارة.
  late int _representativeId;

  FinanceKind get _kind => widget.kind;

  bool get _isEdit => widget.entry != null;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    _amount = TextEditingController(text: AppFormat.editable(entry?.amount));
    _notes = TextEditingController(text: entry?.notes ?? '');
    _treasuryId = entry?.treasuryId;
    _date = entry?.date ?? DateTime.now();
    _representativeId = entry?.representativeId ?? 0;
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

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final request = FinanceEntryRequest(
      amount: AppFormat.parseNumber(_amount.text)!,
      date: _date,
      treasuryId: _treasuryId!,
      notes: _notes.text,
      // المندوب: السيرفر بيسجّل باسمه.
      representativeId: _canAssignRepresentative ? _representativeId : null,
    );
    final entry = widget.entry;
    context.read<TreasuryActionsBloc>().add(
      RunTreasuryActionEvent(
        entry == null
            ? CreateFinanceEntryAction(_kind, request)
            : UpdateFinanceEntryAction(_kind, entry.id, request),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;
    final amount = AppFormat.parseNumber(_amount.text) ?? 0;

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
                title: _kind.key(_isEdit ? 'edit' : 'add').tr(),
                subtitle: entry?.number,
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
                          required: true,
                          onChanged: (d) => setState(() => _date = d),
                        ),
                        TreasuryPickerField(
                          selectedId: _treasuryId,
                          onChanged: (id) => setState(() => _treasuryId = id),
                          // المصروف بس اللي بيخرج من الخزنة.
                          outgoing: _kind.isExpense ? amount : 0,
                          refund: _kind.isExpense && entry != null
                              ? (entry.treasuryId, entry.amount)
                              : null,
                        ),
                        if (_canAssignRepresentative)
                          FinanceRepresentativeField(
                            selectedId: _representativeId,
                            currentName: entry?.representativeName,
                            onChanged: (id) =>
                                setState(() => _representativeId = id),
                          ),
                        AppFormField(
                          label: 'treasury_common.notes',
                          controller: _notes,
                          maxLines: 2,
                          prefixIcon: Icons.notes_outlined,
                        ),
                        const _ErrorText(),
                        BlocBuilder<TreasuryActionsBloc, TreasuryActionsState>(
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
    );
  }
}

/// رسالة السيرفر لو الحفظ فشل ("لا يمكن تسجيل مصروفات من خزائن الأرباح.").
class _ErrorText extends StatelessWidget {
  const _ErrorText();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TreasuryActionsBloc, TreasuryActionsState>(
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
