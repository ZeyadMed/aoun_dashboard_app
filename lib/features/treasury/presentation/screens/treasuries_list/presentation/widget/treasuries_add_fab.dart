import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';

/// زرار "خزنة جديدة" — لـ `Treasury.FullAccess` بس. الليستة بتتحدّث لوحدها
/// بعد الإضافة.
class TreasuriesAddFab extends StatelessWidget {
  const TreasuriesAddFab({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      heroTag: 'treasuries-add-fab',
      onPressed: () => context.push(AppRouter.treasuryCreate),
      backgroundColor: AppColors.mainAppColor,
      icon: Icon(Icons.add, size: 20.sp, color: Colors.white),
      label: Text('treasuries.add'.tr(), style: AppTextTheme.buttonSmall),
    );
  }
}
