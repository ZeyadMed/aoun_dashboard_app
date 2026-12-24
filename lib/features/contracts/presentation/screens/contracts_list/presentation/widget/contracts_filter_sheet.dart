import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/lookup_models.dart';
import '../../../../shared/logic/contract_lookups_bloc.dart';
import '../../../../shared/lookup_picker_sheet.dart';
import '../../../../shared/picker_fields.dart';
import '../../data/contracts_list_model_request.dart';

/// BottomSheet الفلاتر: نوع الدفع، المصدر، الحالة، المندوب، وفترة البيع.
///
/// بترجع الفلاتر الجديدة لما المستخدم يدوس "تطبيق"، و`null` لو قفلها.
abstract final class ContractsFilterSheet {
  const ContractsFilterSheet._();

  static Future<ContractsFilter?> show(
    BuildContext context, {
    required ContractsFilter initial,
  }) {
    final lookups = context.read<ContractLookupsBloc>();

    return showModalBottomSheet<ContractsFilter>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.bgPrimary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) => BlocProvider.value(
        value: lookups,
        child: _FilterView(initial: initial),
      ),
    );
  }
}

class _FilterView extends StatefulWidget {
  const _FilterView({required this.initial});

  final ContractsFilter initial;

  @override
  State<_FilterView> createState() => _FilterViewState();
}

class _FilterViewState extends State<_FilterView> {
  late PaymentType? _paymentType = widget.initial.paymentType;
  late bool? _isDirect = widget.initial.isDirect;
  late ContractStatus? _status = widget.initial.status;
  late int? _representativeId = widget.initial.representativeId;
  late String? _representativeName = widget.initial.representativeName;
  late DateTimeRange? _range = widget.initial.hasDateRange
      ? DateTimeRange(start: widget.initial.fromDate!, end: widget.initial.toDate!)
      : null;

  /// المندوب للأدمن بس، والقايمة نفسها محتاجة `Clients.FullAccess`.
  bool get _canFilterRepresentative {
    final permissions = getIt<PermissionsService>();
    return permissions.canFilterByRepresentative &&
        permissions.canManageContracts;
  }

  void _reset() => setState(() {
        _paymentType = null;
        _isDirect = null;
        _status = null;
        _representativeId = null;
        _representativeName = null;
        _range = null;
      });

  void _apply() => Navigator.of(context).pop(
        ContractsFilter(
          paymentType: _paymentType,
          isDirect: _isDirect,
          status: _status,
          representativeId: _representativeId,
          representativeName: _representativeName,
          fromDate: _range?.start,
          toDate: _range?.end,
        ),
      );

  Future<void> _pickRepresentative() async {
    final picked = await LookupPickerSheet.show(
      context,
      title: 'contracts.representative'.tr(),
      type: LookupType.representatives,
      selectedId: _representativeId,
      allowNone: true,
      noneLabel: 'common.all'.tr(),
    );
    if (picked == null) return;

    setState(() {
      _representativeId = picked.value?.id;
      _representativeName = picked.value?.name;
    });
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 1, 12, 31),
      initialDateRange: _range,
    );
    if (range != null) setState(() => _range = range);
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: context.screenHeight * 0.85),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppSheetHeader(
            title: 'contracts.filters'.tr(),
            showClose: false,
            trailing: TextButton(
              onPressed: _reset,
              child: Text(
                'contracts.clear_filters'.tr(),
                style: AppTextTheme.caption.copyWith(color: AppColors.error),
              ),
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16.h,
                children: [
                  _ChoiceGroup<PaymentType>(
                    title: 'contracts.payment_type'.tr(),
                    value: _paymentType,
                    options: {
                      PaymentType.deferred: PaymentType.deferred.label,
                      PaymentType.cash: PaymentType.cash.label,
                    },
                    onChanged: (v) => setState(() => _paymentType = v),
                  ),
                  _ChoiceGroup<bool>(
                    title: 'contracts.source'.tr(),
                    value: _isDirect,
                    options: {
                      false: 'contracts.from_warehouse'.tr(),
                      true: 'contracts.direct'.tr(),
                    },
                    onChanged: (v) => setState(() => _isDirect = v),
                  ),
                  _ChoiceGroup<ContractStatus>(
                    title: 'contracts.status'.tr(),
                    value: _status,
                    options: {
                      for (final s in ContractStatus.filterable) s: s.label,
                    },
                    onChanged: (v) => setState(() => _status = v),
                  ),
                  if (_canFilterRepresentative)
                    PickerFieldBox(
                      label: 'contracts.representative'.tr(),
                      value: _representativeId == null
                          ? null
                          : (_representativeName ??
                              'contracts.management'.tr()),
                      hint: 'common.all'.tr(),
                      icon: Icons.person_outline,
                      onTap: _pickRepresentative,
                      onClear: () => setState(() {
                        _representativeId = null;
                        _representativeName = null;
                      }),
                    ),
                  _DateRangeField(
                    range: _range,
                    onTap: _pickRange,
                    onClear: () => setState(() => _range = null),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 12.h),
              child: AppSubmitButton(
                label: 'contracts.apply_filters'.tr(),
                onPressed: _apply,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// عنوان وتحته Chips اختيار واحد، وأولها "الكل" (= `null`).
class _ChoiceGroup<T> extends StatelessWidget {
  const _ChoiceGroup({
    required this.title,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String title;
  final T? value;
  final Map<T, String> options;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppFieldLabel(label: title),
        SizedBox(height: 8.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            _Choice(
              label: 'common.all'.tr(),
              selected: value == null,
              onTap: () => onChanged(null),
            ),
            for (final entry in options.entries)
              _Choice(
                label: entry.value,
                selected: value == entry.key,
                onTap: () => onChanged(entry.key),
              ),
          ],
        ),
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20.r),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: selected ? AppColors.mainAppColor : AppColors.bgSecondary,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: selected ? AppColors.mainAppColor : AppColors.border,
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.caption.copyWith(
            color: selected ? Colors.white : AppColors.textSecondary,
            fontWeight: FontWeight.w600,
            fontSize: 12.sp,
          ),
        ),
      ),
    );
  }
}

/// فترة تاريخ البيع، مع زرار مسح لما تكون متحددة.
class _DateRangeField extends StatelessWidget {
  const _DateRangeField({
    required this.range,
    required this.onTap,
    required this.onClear,
  });

  final DateTimeRange? range;
  final VoidCallback onTap;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return PickerFieldBox(
      label: 'contracts.sale_period'.tr(),
      value: range == null
          ? null
          : '${AppFormat.date(range!.start)} - ${AppFormat.date(range!.end)}',
      hint: 'contracts.choose_period'.tr(),
      icon: Icons.date_range_outlined,
      onTap: onTap,
      onClear: onClear,
    );
  }
}
