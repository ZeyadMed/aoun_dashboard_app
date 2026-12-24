import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../contracts/presentation/shared/picker_fields.dart';
import '../../../../../models/treasury_transfer_model.dart';
import '../../../../shared/logic/treasuries_bloc.dart';

/// BottomSheet فلاتر التحويلات: من خزنة، وإلى خزنة، والفترة (على
/// `transferDate`). محتاج [TreasuriesBloc] فوق اللي بيفتحها.
abstract final class TransfersFilterSheet {
  const TransfersFilterSheet._();

  /// بترجع الفلاتر الجديدة، أو `null` لو اتقفلت من غير تطبيق.
  static Future<TransfersFilter?> show(
    BuildContext context,
    TransfersFilter current,
  ) => showModalBottomSheet<TransfersFilter>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => BlocProvider<TreasuriesBloc>.value(
      value: context.read<TreasuriesBloc>(),
      child: _TransfersFilterForm(initial: current),
    ),
  );
}

class _TransfersFilterForm extends StatefulWidget {
  const _TransfersFilterForm({required this.initial});

  final TransfersFilter initial;

  @override
  State<_TransfersFilterForm> createState() => _TransfersFilterFormState();
}

class _TransfersFilterFormState extends State<_TransfersFilterForm> {
  late int? _fromTreasuryId = widget.initial.fromTreasuryId;
  late int? _toTreasuryId = widget.initial.toTreasuryId;
  late DateTime? _from = widget.initial.from;
  late DateTime? _to = widget.initial.to;

  bool get _invalidRange =>
      _from != null && _to != null && _to!.isBefore(_from!);

  void _apply() {
    if (_invalidRange) return;
    Navigator.of(context).pop(
      TransfersFilter(
        fromTreasuryId: _fromTreasuryId,
        toTreasuryId: _toTreasuryId,
        from: _from,
        to: _to,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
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
              title: 'transfers.filter_title'.tr(),
              trailing: TextButton(
                onPressed: () =>
                    Navigator.of(context).pop(const TransfersFilter()),
                child: Text(
                  'treasury_common.clear_filters'.tr(),
                  style: AppTextTheme.caption.copyWith(color: AppColors.error),
                ),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: EdgeInsetsDirectional.fromSTEB(16.w, 0, 16.w, 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 14.h,
                  children: [
                    _TreasuryFilterField(
                      label: 'transfers.from',
                      value: _fromTreasuryId,
                      onChanged: (id) => setState(() => _fromTreasuryId = id),
                    ),
                    _TreasuryFilterField(
                      label: 'transfers.to',
                      value: _toTreasuryId,
                      onChanged: (id) => setState(() => _toTreasuryId = id),
                    ),
                    DatePickerField(
                      label: 'treasury_common.from_date',
                      value: _from,
                      onChanged: (d) => setState(() => _from = d),
                    ),
                    DatePickerField(
                      label: 'treasury_common.to_date',
                      value: _to,
                      onChanged: (d) => setState(() => _to = d),
                    ),
                    if (_invalidRange)
                      Text(
                        'transfers.invalid_range'.tr(),
                        style: AppTextTheme.caption.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                    AppSubmitButton(
                      label: 'treasury_common.apply'.tr(),
                      onPressed: _apply,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// اختيار خزنة للفلترة، وأول خيار "كل الخزن". بيعرض كل الخزن (حتى
/// الموقوفة) لأن التحويلات القديمة ممكن تكون عليها.
class _TreasuryFilterField extends StatelessWidget {
  const _TreasuryFilterField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  /// مفتاح ترجمة.
  final String label;
  final int? value;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TreasuriesBloc, TreasuriesState>(
      builder: (context, state) {
        final treasuries = context.read<TreasuriesBloc>().all;
        final selected = treasuries.any((t) => t.id == value) ? value : null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppFieldLabel(label: label.tr()),
            SizedBox(height: 6.h),
            DropdownButtonFormField<int?>(
              key: ValueKey('$label-${treasuries.length}-$selected'),
              initialValue: selected,
              isExpanded: true,
              onChanged: onChanged,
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
                DropdownMenuItem<int?>(
                  child: Text(
                    'treasury_common.all_treasuries'.tr(),
                    style: AppTextTheme.body2,
                  ),
                ),
                for (final t in treasuries)
                  DropdownMenuItem<int?>(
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
          ],
        );
      },
    );
  }
}
