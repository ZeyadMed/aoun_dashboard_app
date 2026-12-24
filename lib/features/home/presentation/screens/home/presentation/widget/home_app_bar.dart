import 'package:aoun_dashboard_app/core/theme/app_colors.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/widgets/common_widget/custom_app_bar.dart';
import '../../../../shared/drawer/app_drawer_shell.dart';

/// الـ AppBar: زرار المنيو، والعنوان، وأيقونة فحص التوازن (للأدمن بس — بترجع 403 للمندوب).
class HomeAppBar extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomAppBar(
      title: 'home.title',
      leading: IconButton(
        tooltip: 'drawer.open'.tr(),
        onPressed: () => AppDrawerShell.of(context).toggle(),
        icon: Icon(Icons.menu_rounded, size: 26.sp),
        color: AppColors.mainAppColor,
      ),
      actions: [
        if (getIt<PermissionsService>().canViewBalanceCheck)
          IconButton(
            tooltip: 'home.balance_check_tooltip'.tr(),
            onPressed: () => context.push(AppRouter.balanceCheck),
            icon: Icon(Icons.balance_outlined, size: 24.sp),
          ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
