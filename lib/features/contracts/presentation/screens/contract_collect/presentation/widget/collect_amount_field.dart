import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';

/// مبلغ سريع تحت حقل المبلغ: العنوان (مترجم جاهز) والقيمة.
typedef QuickAmount = (String label, num value);

/// حقل المبلغ (لوحة أرقام)، وتحته Chips سريعة بتملاه بقيمة جاهزة.
class CollectAmountField extends StatelessWidget {
  const CollectAmountField({
    super.key,
    required this.controller,
    required this.validator,
    this.quickAmounts = const [],
  });

  final TextEditingController controller;
  final String? Function(String?) validator;

  /// "القسط القادم"، "المتأخر"، "سداد كامل" — فاضية في التعديل.
  final List<QuickAmount> quickAmounts;

  void _fill(num value) {
    final text = AppFormat.editable(value);
    controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppFormField(
          label: 'installments.amount',
          controller: controller,
          required: true,
          validator: validator,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: AppInputFormatters.decimal(),
          prefixIcon: Icons.payments_outlined,
        ),
        if (quickAmounts.isNotEmpty) ...[
          SizedBox(height: 8.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              for (final (label, value) in quickAmounts)
                ActionChip(
                  label: Text(label),
                  onPressed: () => _fill(value),
                  backgroundColor: AppColors.bgSecondary,
                  side: const BorderSide(color: AppColors.border),
                  labelStyle: AppTextTheme.caption.copyWith(
                    color: AppColors.mainAppColor,
                    fontWeight: FontWeight.w600,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// المبالغ السريعة من تفاصيل العقد (بتتخفى لو قيمتها صفر).
abstract final class CollectQuickAmounts {
  const CollectQuickAmounts._();

  static List<QuickAmount> of({
    required num? nextInstallment,
    required num overdue,
    required num totalRemaining,
  }) {
    String money(num value) => AppFormat.money(value);

    return [
      if (nextInstallment != null && nextInstallment > 0)
        (
          'installments.quick_next'
              .tr(namedArgs: {'amount': money(nextInstallment)}),
          nextInstallment,
        ),
      if (overdue > 0)
        (
          'installments.quick_overdue'.tr(namedArgs: {'amount': money(overdue)}),
          overdue,
        ),
      if (totalRemaining > 0)
        (
          'installments.quick_full'
              .tr(namedArgs: {'amount': money(totalRemaining)}),
          totalRemaining,
        ),
    ];
  }
}
