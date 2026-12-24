import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';

/// spinner صغير + "جاري تحميل البيانات..." في النص.
class DirectContractLoader extends StatelessWidget {
  const DirectContractLoader({super.key, required this.message});

  /// مفتاح ترجمة.
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 40.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 16.sp,
            height: 16.sp,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.textHint,
            ),
          ),
          SizedBox(width: 8.w),
          Flexible(
            child: Text(
              message.tr(),
              style: AppTextTheme.body2.copyWith(color: AppColors.textHint),
            ),
          ),
        ],
      ),
    );
  }
}
