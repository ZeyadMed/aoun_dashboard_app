import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../shared/sub_account_form_sheet.dart';

/// "+ حساب جديد" — محتاج `SubAccounts.FullAccess`.
class SubAccountsAddFab extends StatelessWidget {
  const SubAccountsAddFab({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canManageSubAccounts) {
      return const SizedBox.shrink();
    }

    return FloatingActionButton.extended(
      heroTag: 'sub-accounts-add',
      backgroundColor: AppColors.mainAppColor,
      onPressed: () => SubAccountFormSheet.show(context),
      icon: Icon(Icons.add, size: 22.sp, color: Colors.white),
      label: Text(
        'sub_accounts.add_short'.tr(),
        style: AppTextTheme.buttonSmall,
      ),
    );
  }
}
