import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/sub_account_voucher_model.dart';
import '../../../../shared/sub_account_transfer_sheet.dart';
import '../../../../shared/sub_account_voucher_sheet.dart';
import '../logic/sub_account_statement_bloc.dart';

/// صرف للحساب ⬆️ (أخضر)، وتوريد للخزنة ⬇️ (برتقالي)، وتحويل ⇄ (الحساب
/// الحالي متحدد كمصدر) — `SubAccounts.FullAccess`.
class SubAccountStatementActions extends StatelessWidget {
  const SubAccountStatementActions({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canManageSubAccounts) {
      return const SizedBox.shrink();
    }

    return BlocBuilder<SubAccountStatementBloc, PagedState<SubAccountVoucher>>(
      builder: (context, _) {
        final account = context.read<SubAccountStatementBloc>().account;
        if (account == null) return const SizedBox.shrink();

        return Padding(
          padding: EdgeInsets.only(top: 12.h),
          child: Row(
            spacing: 8.w,
            children: [
              _ActionButton(
                label: 'sub_accounts.disburse'.tr(),
                icon: Icons.north_rounded,
                color: AppColors.success,
                background: AppColors.successLight,
                onTap: () =>
                    SubAccountVoucherSheet.show(context, account: account),
              ),
              _ActionButton(
                label: 'sub_accounts.collect'.tr(),
                icon: Icons.south_rounded,
                color: AppColors.orange,
                background: AppColors.orangeLight,
                onTap: () => SubAccountVoucherSheet.show(
                  context,
                  account: account,
                  type: VoucherType.payment,
                ),
              ),
              _ActionButton(
                label: 'sub_accounts.transfer'.tr(),
                icon: Icons.swap_horiz_rounded,
                color: AppColors.mainAppColor,
                background: AppColors.mainLight,
                onTap: () =>
                    SubAccountTransferSheet.show(context, source: account),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.background,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final Color background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(12.r),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12.r),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 6.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 4.h,
              children: [
                Icon(icon, size: 22.sp, color: color),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.caption.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
