import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/monthly_profits_model.dart';

/// BottomSheet شرح رقم: العنوان والمعادلة من `explanations`.
abstract final class ProfitsExplanationSheet {
  const ProfitsExplanationSheet._();

  static Future<void> show(
    BuildContext context, {
    required String fallbackTitle,
    ProfitExplanation? explanation,
  }) {
    final title = (explanation?.title.isNotEmpty ?? false)
        ? explanation!.title
        : fallbackTitle;
    final formula = (explanation?.formula.isNotEmpty ?? false)
        ? explanation!.formula
        : 'profits.explanation_missing'.tr();

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.bgPrimary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (context) => SingleChildScrollView(
        padding: EdgeInsets.only(bottom: 24.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSheetHeader(title: title),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Container(
                padding: EdgeInsets.all(14.r),
                decoration: BoxDecoration(
                  color: AppColors.infoLight,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.calculate_outlined,
                      size: 20.sp,
                      color: AppColors.info,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        formula,
                        maxLines: 20,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextTheme.body2.copyWith(
                          color: AppColors.textPrimary,
                          height: 1.6,
                        ),
                      ),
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
