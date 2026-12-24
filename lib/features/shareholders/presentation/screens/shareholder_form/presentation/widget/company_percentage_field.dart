import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import 'shareholder_form_controller.dart';

/// نسبة الشركة: Slider + حقل رقم، وتحتهم شرح "الشركة هتاخد X% ...".
class CompanyPercentageField extends StatelessWidget {
  const CompanyPercentageField({super.key, required this.controller});

  final ShareholderFormController controller;

  String? _validate(String? text) {
    final value = AppFormat.parseNumber(text);
    if (value == null) return 'common.required_field'.tr();
    if (value < 0 || value > 100) return 'shareholders.percentage_range'.tr();
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6.h,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Slider(
                  value: c.companyPercentage,
                  max: 100,
                  divisions: 100,
                  label: AppFormat.percent(c.companyPercentage),
                  onChanged: c.setPercentage,
                ),
              ),
              SizedBox(width: 8.w),
              SizedBox(
                width: 96.w,
                child: AppFormField(
                  label: 'shareholders.company_percentage',
                  controller: c.percentage,
                  required: true,
                  validator: _validate,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: AppInputFormatters.decimal(),
                  onChanged: c.onPercentageTyped,
                ),
              ),
            ],
          ),
          Text(
            'shareholders.company_percentage_hint'.tr(
              namedArgs: {'percent': AppFormat.percent(c.companyPercentage)},
            ),
            style: AppTextTheme.caption.copyWith(
              fontSize: 11.sp,
              color: AppColors.mainAppColor,
            ),
          ),
        ],
      ),
    );
  }
}
