import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/enum/status.dart';
import '../../../../core/helpers/helpers.dart';
import '../../../../core/service_locator/init/init.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../contracts/presentation/shared/picker_fields.dart';
import '../../../suppliers/presentation/shared/sheet_error_text.dart';
import '../../models/capital_transaction_model.dart';
import '../../models/shareholder_model.dart';
import 'logic/shareholder_actions_bloc.dart';
import 'sheet_frame.dart';

/// BottomSheet رسملة ربح مساهم واحد (كله أو جزء منه).
///
/// بترجع `true` لو الرسملة نجحت.
abstract final class CapitalizeProfitSheet {
  const CapitalizeProfitSheet._();

  static Future<bool> show(
    BuildContext context, {
    required Shareholder shareholder,
  }) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider<ShareholderActionsBloc>(
        create: (_) => getIt<ShareholderActionsBloc>(),
        child: _CapitalizeForm(shareholder: shareholder),
      ),
    );

    if (saved == true && context.mounted) {
      AppSnack.success(context, 'shareholders.capitalize_success'.tr());
    }
    return saved == true;
  }
}

/// "الربح المعلّق" بخط كبير، والمبلغ و Chips "الكل" / "50%"، وحسبة لايف
/// لنصيب الشركة واللي هيتضاف لرأس المال.
class _CapitalizeForm extends StatefulWidget {
  const _CapitalizeForm({required this.shareholder});

  final Shareholder shareholder;

  @override
  State<_CapitalizeForm> createState() => _CapitalizeFormState();
}

class _CapitalizeFormState extends State<_CapitalizeForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount = TextEditingController(
    text: AppFormat.editable(widget.shareholder.accruedProfit),
  );
  final _notes = TextEditingController();
  DateTime _date = DateTime.now();

  num get _accrued => widget.shareholder.accruedProfit;

  @override
  void dispose() {
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _setAmount(num value) => setState(
    () => _amount.text = AppFormat.editable(AppFormat.round2(value)),
  );

  String? _validate(String? text) {
    final value = AppFormat.parseNumber(text);
    if (value == null) return 'common.required_field'.tr();
    if (value <= 0) return 'shareholders.amount_positive'.tr();
    if (value > _accrued) {
      return 'shareholders.capitalize_exceeds'.tr(
        namedArgs: {'max': AppFormat.money(_accrued)},
      );
    }
    return null;
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<ShareholderActionsBloc>().add(
      CapitalizeProfitEvent(
        widget.shareholder.id,
        CapitalizeProfitRequest(
          amount: AppFormat.parseNumber(_amount.text)!,
          date: _date,
          notes: _notes.text,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ShareholderActionsBloc, ShareholderActionsState>(
      listenWhen: (p, c) => p.status != c.status && c.status == Status.success,
      listener: (context, _) => Navigator.of(context).pop(true),
      child: SheetFrame(
        formKey: _formKey,
        title: 'shareholders.capitalize_title'.tr(),
        subtitle: widget.shareholder.name,
        children: [
          _AccruedHeader(amount: _accrued),
          AppFormField(
            label: 'shareholders.capitalize_amount',
            controller: _amount,
            required: true,
            validator: _validate,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: AppInputFormatters.decimal(),
            prefixIcon: Icons.star_outline_rounded,
            onChanged: (_) => setState(() {}),
          ),
          Wrap(
            spacing: 8.w,
            children: [
              ActionChip(
                label: Text('common.all'.tr(), style: AppTextTheme.caption),
                onPressed: () => _setAmount(_accrued),
              ),
              ActionChip(
                label: Text('50%', style: AppTextTheme.caption),
                onPressed: () => _setAmount(_accrued / 2),
              ),
            ],
          ),
          _LiveSplit(
            amount: AppFormat.parseNumber(_amount.text) ?? 0,
            companyPercentage: widget.shareholder.companyPercentage,
          ),
          DatePickerField(
            label: 'shareholders.date',
            value: _date,
            required: true,
            onChanged: (d) => setState(() => _date = d),
          ),
          AppFormField(
            label: 'shareholders.notes',
            controller: _notes,
            maxLines: 2,
            prefixIcon: Icons.notes_outlined,
          ),
          const SheetErrorText<
            ShareholderActionsBloc,
            ShareholderActionsState
          >(),
          BlocBuilder<ShareholderActionsBloc, ShareholderActionsState>(
            buildWhen: (p, c) => p.status != c.status,
            builder: (context, state) => AppSubmitButton(
              label: 'shareholders.capitalize_action'.tr(),
              color: AppColors.violet,
              icon: Icons.star_rounded,
              loading:
                  state.status == Status.loading ||
                  state.status == Status.success,
              onPressed: _submit,
            ),
          ),
        ],
      ),
    );
  }
}

class _AccruedHeader extends StatelessWidget {
  const _AccruedHeader({required this.amount});

  final num amount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.violetLight,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        children: [
          Text('shareholders.accrued_profit'.tr(), style: AppTextTheme.caption),
          SizedBox(height: 4.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              AppFormat.money(amount),
              maxLines: 1,
              style: AppTextTheme.h1.copyWith(color: AppColors.violet),
            ),
          ),
        ],
      ),
    );
  }
}

/// "نصيب الشركة (20%): 704.15 · يضاف لرأس المال: 2,816.60".
class _LiveSplit extends StatelessWidget {
  const _LiveSplit({required this.amount, required this.companyPercentage});

  final num amount;
  final num companyPercentage;

  @override
  Widget build(BuildContext context) {
    final company = AppFormat.round2(amount * companyPercentage / 100);
    final capital = AppFormat.round2(amount - company);

    return Text(
      'shareholders.capitalize_split'.tr(
        namedArgs: {
          'percent': AppFormat.percent(companyPercentage),
          'company': AppFormat.number(company),
          'capital': AppFormat.number(capital),
        },
      ),
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      style: AppTextTheme.caption.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
