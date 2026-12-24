import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/enum/status.dart';
import '../../../../core/helpers/helpers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../models/treasury_model.dart';
import 'logic/treasuries_bloc.dart';
import 'treasury_widgets.dart';

/// اختيار خزنة في أي فورم في الموديول — محتاج [TreasuriesBloc] فوق في الشجرة.
///
/// - الخيارات: الخزن المفعّلة ومن غير خزن الأرباح (نفس `treasuries/lookup`).
/// - تحت الحقل: رصيد الخزنة المختارة (أحمر لو سالب).
/// - [outgoing] > 0: لو الرصيد هيبقى سالب بعد الخصم بيظهر تحذير أصفر —
///   تنبيه مش منع (السيرفر بيسمح بالسالب).
/// - لو فيه خزنة واحدة بس (المندوب غالباً) بتتختار تلقائياً.
class TreasuryPickerField extends StatefulWidget {
  const TreasuryPickerField({
    super.key,
    required this.selectedId,
    required this.onChanged,
    this.label = 'treasury_common.treasury',
    this.required = true,
    this.outgoing = 0,
    this.refund,
    this.excludeId,
    this.enabled = true,
    this.autoSelectSingle = true,
  });

  final int? selectedId;
  final ValueChanged<int?> onChanged;

  /// مفتاح ترجمة.
  final String label;
  final bool required;

  /// المبلغ اللي هيخرج من الخزنة المختارة (0 = مفيش تحذير).
  final num outgoing;

  /// في التعديل: (id الخزنة القديمة، المبلغ القديم) — بيرجع لرصيدها قبل
  /// حساب التحذير.
  final (int, num)? refund;

  /// خزنة متتعرضش (الخزنة "من" في فورم التحويل).
  final int? excludeId;
  final bool enabled;
  final bool autoSelectSingle;

  @override
  State<TreasuryPickerField> createState() => _TreasuryPickerFieldState();
}

class _TreasuryPickerFieldState extends State<TreasuryPickerField> {
  bool _autoSelected = false;

  List<Treasury> _options(TreasuriesBloc bloc) {
    final options = bloc.selectable
        .where((t) => t.id != widget.excludeId)
        .toList();
    // الخزنة المختارة حالياً (في التعديل) بتفضل ظاهرة حتى لو اتوقفت.
    final current = bloc.byId(widget.selectedId);
    if (current != null && !options.contains(current)) {
      options.insert(0, current);
    }
    return options;
  }

  void _maybeAutoSelect(List<Treasury> options) {
    if (_autoSelected ||
        !widget.autoSelectSingle ||
        widget.selectedId != null ||
        options.length != 1) {
      return;
    }
    _autoSelected = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onChanged(options.first.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TreasuriesBloc, TreasuriesState>(
      builder: (context, state) {
        final bloc = context.read<TreasuriesBloc>();
        final options = _options(bloc);
        _maybeAutoSelect(options);

        final selected = bloc.byId(widget.selectedId);
        final refund = widget.refund;
        final balance = selected == null
            ? null
            : selected.currentBalance +
                  (refund != null && refund.$1 == selected.id ? refund.$2 : 0);
        final after = balance == null ? null : balance - widget.outgoing;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppFieldLabel(label: widget.label.tr(), required: widget.required),
            SizedBox(height: 6.h),
            DropdownButtonFormField<int>(
              // بيتبني من جديد لما القايمة توصل عشان القيمة المختارة تظهر.
              key: ValueKey(
                'treasury-${widget.label}-${options.length}-${widget.selectedId}',
              ),
              initialValue: options.any((t) => t.id == widget.selectedId)
                  ? widget.selectedId
                  : null,
              isExpanded: true,
              validator: (id) => widget.required && id == null
                  ? 'common.required_field'.tr()
                  : null,
              onChanged: widget.enabled ? widget.onChanged : null,
              hint: Text(
                state.status == Status.loading && options.isEmpty
                    ? 'common.loading'.tr()
                    : 'treasury_common.choose_treasury'.tr(),
                style: AppTextTheme.caption,
              ),
              decoration: InputDecoration(
                prefixIcon: Icon(
                  Icons.account_balance_outlined,
                  size: 18.sp,
                  color: AppColors.textHint,
                ),
                filled: true,
                fillColor: AppColors.bgSecondary,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12.w,
                  vertical: 12.h,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
              items: [
                for (final t in options)
                  DropdownMenuItem(
                    value: t.id,
                    child: Text(
                      t.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.body2,
                    ),
                  ),
              ],
            ),
            if (state.status == Status.failure && options.isEmpty) ...[
              SizedBox(height: 4.h),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => bloc.add(const LoadTreasuriesEvent()),
                  icon: Icon(Icons.refresh, size: 16.sp),
                  label: Text('common.retry'.tr(), style: AppTextTheme.caption),
                ),
              ),
            ],
            if (balance != null) ...[
              SizedBox(height: 4.h),
              Row(
                children: [
                  Text(
                    'treasury_common.current_balance'.tr(),
                    style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                  ),
                  SizedBox(width: 4.w),
                  Flexible(
                    child: SignedMoneyText(
                      balance,
                      positiveColor: AppColors.textSecondary,
                      style: AppTextTheme.captionBold,
                    ),
                  ),
                ],
              ),
            ],
            if (after != null && after < 0 && widget.outgoing > 0) ...[
              SizedBox(height: 6.h),
              TreasuryBanner(
                message: 'treasury_common.negative_warning'.tr(
                  namedArgs: {'amount': AppFormat.money(after)},
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
