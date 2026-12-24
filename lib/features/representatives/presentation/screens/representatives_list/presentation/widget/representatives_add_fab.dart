import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';

/// زرار "+ مندوب". الليستة بتتحدّث لوحدها بعد الإضافة.
class RepresentativesAddFab extends StatelessWidget {
  const RepresentativesAddFab({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      heroTag: 'representatives-add-fab',
      onPressed: () => context.push(AppRouter.representativeCreate),
      backgroundColor: AppColors.mainAppColor,
      icon: Icon(Icons.add, size: 20.sp, color: Colors.white),
      label: Text('representatives.add'.tr(), style: AppTextTheme.buttonSmall),
    );
  }
}
