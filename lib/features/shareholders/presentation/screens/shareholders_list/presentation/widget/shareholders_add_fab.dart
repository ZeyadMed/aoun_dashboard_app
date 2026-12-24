import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';

/// "+ مساهم جديد" — `Shareholders.FullAccess`.
class ShareholdersAddFab extends StatelessWidget {
  const ShareholdersAddFab({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canEditShareholders) {
      return const SizedBox.shrink();
    }

    return FloatingActionButton.extended(
      heroTag: 'shareholders-add',
      backgroundColor: AppColors.mainAppColor,
      onPressed: () => context.push(AppRouter.shareholderCreate),
      icon: Icon(
        Icons.person_add_alt_1_outlined,
        size: 22.sp,
        color: Colors.white,
      ),
      label: Text(
        'shareholders.add_short'.tr(),
        style: AppTextTheme.buttonSmall,
      ),
    );
  }
}
