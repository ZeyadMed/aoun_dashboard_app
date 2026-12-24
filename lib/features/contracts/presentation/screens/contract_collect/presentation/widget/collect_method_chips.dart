import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../data/contract_collect_model_request.dart';

/// طريقة الدفع: كاش، تحويل بنكي، محفظة إلكترونية، أخرى.
class CollectMethodChips extends StatelessWidget {
  const CollectMethodChips({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final CollectPaymentMethod value;
  final ValueChanged<CollectPaymentMethod> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppFieldLabel(label: 'installments.method_title'.tr()),
        SizedBox(height: 8.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            for (final method in CollectPaymentMethod.values)
              ChoiceChip(
                label: Text(method.label),
                selected: method == value,
                onSelected: (_) => onChanged(method),
                showCheckmark: false,
                selectedColor: AppColors.mainLight,
                backgroundColor: AppColors.bgSecondary,
                side: BorderSide(
                  color: method == value
                      ? AppColors.mainAppColor
                      : AppColors.border,
                ),
                labelStyle: AppTextTheme.caption.copyWith(
                  color: method == value
                      ? AppColors.mainAppColor
                      : AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20.r),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
