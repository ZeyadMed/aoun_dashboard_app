import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';

/// رسالة صغيرة مكان محتوى تبويب فاضي (كـ sliver).
class ContractTabEmpty extends StatelessWidget {
  const ContractTabEmpty({super.key, required this.icon, required this.message});

  final IconData icon;

  /// نص مترجم جاهز.
  final String message;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 40.h),
        child: Column(
          children: [
            Icon(icon, size: 40.sp, color: AppColors.textHint),
            SizedBox(height: 12.h),
            Text(
              message,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.caption,
            ),
          ],
        ),
      ),
    );
  }
}
