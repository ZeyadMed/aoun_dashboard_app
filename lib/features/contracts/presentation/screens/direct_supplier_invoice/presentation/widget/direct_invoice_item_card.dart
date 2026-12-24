import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../shared/direct/direct_fields.dart';
import '../../../../shared/fields_row.dart';
import 'direct_invoice_controller.dart';

/// سطر في الفاتورة: الاسم، الكمية (3 عشري)، سعر الوحدة، الخصم (مبلغ
/// للسطر كله)، وإجمالي السطر.
class DirectInvoiceItemCard extends StatelessWidget {
  const DirectInvoiceItemCard({
    super.key,
    required this.controller,
    required this.line,
    required this.index,
  });

  final DirectInvoiceController controller;
  final DirectInvoiceLineDraft line;
  final int index;

  static const _decimal = TextInputType.numberWithOptions(decimal: true);

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final canRemove = c.lines.length > 1;

    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10.h,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'direct_contract.item_n'.tr(namedArgs: {'n': '${index + 1}'}),
                  style: AppTextTheme.caption.copyWith(
                    fontSize: 11.sp,
                    color: AppColors.textHint,
                  ),
                ),
              ),
              if (canRemove)
                InkWell(
                  onTap: () => c.removeLine(line),
                  borderRadius: BorderRadius.circular(6.r),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 6.w,
                      vertical: 2.h,
                    ),
                    child: Text(
                      'direct_contract.remove_item'.tr(),
                      style: AppTextTheme.caption.copyWith(
                        fontSize: 11.sp,
                        color: AppColors.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          DirectTextField(
            label: 'direct_contract.product_name'.tr(),
            required: true,
            controller: line.name,
            hint: 'direct_invoice.product_hint'.tr(),
            maxLength: 200,
            errorText: c.visibleNameError(line),
            onChanged: (_) => c.touch((line.key, #name)),
          ),
          FieldsRow(
            children: [
              DirectTextField(
                label: 'direct_contract.quantity'.tr(),
                controller: line.quantity,
                ltr: true,
                keyboardType: _decimal,
                inputFormatters: AppInputFormatters.decimal(decimals: 3),
                errorText: c.visibleQuantityError(line),
                onChanged: (_) => c.touch((line.key, #qty)),
              ),
              DirectTextField(
                label: 'direct_invoice.unit_price'.tr(),
                controller: line.unitPrice,
                ltr: true,
                keyboardType: _decimal,
                inputFormatters: AppInputFormatters.decimal(),
                errorText: c.visibleUnitPriceError(line),
                onChanged: (_) => c.touch((line.key, #price)),
              ),
              DirectTextField(
                label: 'direct_invoice.discount'.tr(),
                controller: line.discount,
                ltr: true,
                keyboardType: _decimal,
                inputFormatters: AppInputFormatters.decimal(),
                errorText: c.visibleDiscountError(line),
                onChanged: (_) => c.touch((line.key, #discount)),
              ),
            ],
          ),
          const _DashedLine(),
          Row(
            children: [
              Expanded(
                child: Text(
                  'direct_contract.item_total'.tr(),
                  style: AppTextTheme.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Text(
                AppFormat.money(line.net),
                style: AppTextTheme.caption.copyWith(
                  fontSize: 13.sp,
                  color: AppColors.mainAppColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DashedLine extends StatelessWidget {
  const _DashedLine();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final dash = 4.w;
        final count = (constraints.maxWidth / (dash * 2)).floor();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < count; i++)
              SizedBox(
                width: dash,
                height: 1,
                child: ColoredBox(color: AppColors.borderDark),
              ),
          ],
        );
      },
    );
  }
}
