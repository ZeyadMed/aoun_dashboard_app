import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../models/sub_account_model.dart';
import '../../../../../models/sub_account_voucher_model.dart';
import '../../../../shared/sub_account_dialogs.dart';
import '../../../../shared/sub_account_form_sheet.dart';
import '../logic/sub_account_statement_bloc.dart';

/// تعديل الحساب، وحذفه (بيظهر بس لو الرصيد صفر) — `SubAccounts.FullAccess`.
class SubAccountStatementAppBarActions extends StatelessWidget {
  const SubAccountStatementAppBarActions({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canManageSubAccounts) {
      return const SizedBox.shrink();
    }

    return BlocBuilder<SubAccountStatementBloc, PagedState<SubAccountVoucher>>(
      builder: (context, _) {
        final SubAccount? account = context
            .read<SubAccountStatementBloc>()
            .account;
        if (account == null) return const SizedBox.shrink();

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'common.edit'.tr(),
              onPressed: () =>
                  SubAccountFormSheet.show(context, account: account),
              icon: Icon(Icons.edit_outlined, size: 22.sp),
            ),
            if (account.canDelete)
              IconButton(
                tooltip: 'common.delete'.tr(),
                onPressed: () =>
                    SubAccountDialogs.deleteAccount(context, account),
                icon: Icon(
                  Icons.delete_outline,
                  size: 22.sp,
                  color: AppColors.error,
                ),
              ),
          ],
        );
      },
    );
  }
}
