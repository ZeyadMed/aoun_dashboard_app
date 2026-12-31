import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/widgets/common_widget/pdf_share_button.dart';
import '../../../../../models/sub_account_model.dart';
import '../../../../../models/sub_account_voucher_model.dart';
import '../../../../shared/sub_account_dialogs.dart';
import '../../../../shared/sub_account_form_sheet.dart';
import '../../../../shared/sub_accounts_pdf.dart';
import '../logic/sub_account_statement_bloc.dart';

/// مشاركة الكشف PDF للكل، وتعديل الحساب وحذفه (لو الرصيد صفر) لـ
/// `SubAccounts.FullAccess`.
class SubAccountStatementAppBarActions extends StatelessWidget {
  const SubAccountStatementAppBarActions({super.key});

  @override
  Widget build(BuildContext context) {
    final canManage = getIt<PermissionsService>().canManageSubAccounts;

    return BlocBuilder<SubAccountStatementBloc, PagedState<SubAccountVoucher>>(
      builder: (context, _) {
        final SubAccount? account = context
            .read<SubAccountStatementBloc>()
            .account;
        if (account == null) return const SizedBox.shrink();

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PdfShareButton(
              tooltip: 'sub_accounts.share_statement'.tr(),
              onBuild: () => _pdf(context.read<SubAccountStatementBloc>()),
            ),
            if (canManage)
              IconButton(
                tooltip: 'common.edit'.tr(),
                onPressed: () =>
                    SubAccountFormSheet.show(context, account: account),
                icon: Icon(Icons.edit_outlined, size: 22.sp),
              ),
            if (canManage && account.canDelete)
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

  static Future<PdfFile?> _pdf(SubAccountStatementBloc bloc) async {
    final result = await bloc.fetchAll();
    final statement = result.fold((_) => null, (s) => s);
    if (statement == null) return null;
    final date = AppFormat.apiDate(DateTime.now());
    return (
      bytes: await SubAccountsPdf.build([statement]),
      name: 'sub-account-${statement.account.id}-$date.pdf',
    );
  }
}
