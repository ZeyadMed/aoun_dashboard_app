import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';

class AppUsersAddFab extends StatelessWidget {
  const AppUsersAddFab({super.key});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      heroTag: 'app-users-add',
      backgroundColor: AppColors.mainAppColor,
      foregroundColor: AppColors.whiteColor,
      onPressed: () => context.push(AppRouter.appUserCreate),
      icon: Icon(Icons.person_add_alt_1_outlined, size: 20.sp),
      label: Text(
        'app_users.add'.tr(),
        style: AppTextTheme.button.copyWith(color: AppColors.whiteColor),
      ),
    );
  }
}
