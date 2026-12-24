import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../shared/direct/direct_fields.dart';
import '../../../../shared/fields_row.dart';
import '../../data/direct_contract_model_request.dart';

/// صنف في العقد — كل الحقول read-only (بتتملى من فاتورة المورد بس).
class DirectItemCard extends StatelessWidget {
  const DirectItemCard({
    super.key,
    required this.index,
    required this.item,
    this.onRemove,
  });

  final int index;
  final DirectContractItem item;

  /// `null` = صنف واحد بس (مفيش حذف).
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final onRemove = this.onRemove;

    return Container(
      padding: EdgeInsets.all(12.w),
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
              if (onRemove != null)
                InkWell(
                  onTap: onRemove,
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
          DirectReadOnlyField(
            label: 'direct_contract.product_name'.tr(),
            required: true,
            value: item.productName,
            placeholder: 'direct_contract.product_name_auto'.tr(),
          ),
          FieldsRow(
            children: [
              DirectReadOnlyField(
                label: 'direct_contract.cost_price'.tr(),
                value: item.hasName ? AppFormat.number(item.purchasePrice) : '',
                ltr: true,
              ),
              DirectReadOnlyField(
                label: 'direct_contract.quantity'.tr(),
                value: item.hasName ? AppFormat.quantity(item.quantity) : '',
                ltr: true,
              ),
              DirectReadOnlyField(
                label: 'direct_contract.item_total'.tr(),
                value: AppFormat.money(item.total),
                centered: true,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
