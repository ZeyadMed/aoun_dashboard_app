import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';

/// العقد مكتمل أو ملغي، أو الدفعة مش قابلة للتعديل — رسالة وزرار رجوع.
class CollectBlockedView extends StatelessWidget {
  const CollectBlockedView({super.key, required this.message});

  /// نص مترجم جاهز.
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 40.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72.r,
              height: 72.r,
              decoration: const BoxDecoration(
                color: AppColors.warningLight,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.block_outlined,
                size: 34.sp,
                color: AppColors.warning,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextTheme.body1.copyWith(fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 20.h),
            OutlinedButton(
              onPressed: () => context.pop(),
              style: OutlinedButton.styleFrom(
                minimumSize: Size(160.w, 44.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Text('common.back'.tr(), style: AppTextTheme.body2),
            ),
          ],
        ),
      ),
    );
  }
}
