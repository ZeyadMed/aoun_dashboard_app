import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import 'voucher_form_controller.dart';

/// المبلغ وتحته Chips سريعة بتزوّد عليه.
class VoucherAmountField extends StatelessWidget {
  const VoucherAmountField({super.key, required this.controller});

  final VoucherFormController controller;

  static const List<num> _quickAmounts = [100, 500, 1000, 5000];

  static String? _validate(String? text) {
    final value = AppFormat.parseNumber(text);
    if (value == null) return 'common.required_field'.tr();
    if (value <= 0) return 'treasury_common.amount_positive'.tr();
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8.h,
      children: [
        AppFormField(
          label: 'treasury_common.amount',
          controller: controller.amount,
          required: true,
          validator: _validate,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: AppInputFormatters.decimal(),
          prefixIcon: Icons.payments_outlined,
          onChanged: (_) => controller.amountChanged(),
        ),
        Wrap(
          spacing: 8.w,
          runSpacing: 4.h,
          children: [
            for (final value in _quickAmounts)
              ActionChip(
                visualDensity: VisualDensity.compact,
                onPressed: () => controller.addAmount(value),
                label: Text(
                  '+${AppFormat.number(value)}',
                  textDirection: TextDirection.ltr,
                  style: AppTextTheme.caption.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
