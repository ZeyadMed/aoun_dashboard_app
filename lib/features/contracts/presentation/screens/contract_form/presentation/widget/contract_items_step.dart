import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import 'contract_cost_summary.dart';
import 'contract_form_controller.dart';
import 'contract_item_card.dart';

/// الخطوة 2: الأصناف — صنف واحد على الأقل، و"+ إضافة صنف".
class ContractItemsStep extends StatelessWidget {
  const ContractItemsStep({super.key, required this.controller});

  final ContractFormController controller;

  @override
  Widget build(BuildContext context) {
    final items = controller.items;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12.h,
      children: [
        for (var i = 0; i < items.length; i++)
          ContractItemCard(
            key: items[i].key,
            controller: controller,
            item: items[i],
            index: i,
          ),
        OutlinedButton.icon(
          onPressed: controller.addItem,
          style: OutlinedButton.styleFrom(
            minimumSize: Size(double.infinity, 46.h),
            side: const BorderSide(color: AppColors.mainAppColor),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
          ),
          icon: Icon(Icons.add, size: 20.sp, color: AppColors.mainAppColor),
          label: Text(
            'contracts.add_item'.tr(),
            style: AppTextTheme.body2.copyWith(
              color: AppColors.mainAppColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (controller.isDirect) ContractCostSummary(controller: controller),
      ],
    );
  }
}
