import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../clients/presentation/shared/client_avatar.dart';
import '../../../../../../clients/presentation/shared/client_contact_actions.dart';
import '../../../../../models/sub_account_voucher_model.dart';
import '../../../../shared/sub_account_widgets.dart';
import '../logic/sub_account_statement_bloc.dart';

/// الاسم، والموبايل (اتصال وواتساب)، و Chip المالك، والرصيد الحالي بخط
/// كبير وبنفس ألوان الليستة.
class SubAccountStatementHeader extends StatelessWidget {
  const SubAccountStatementHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SubAccountStatementBloc, PagedState<SubAccountVoucher>>(
      builder: (context, _) {
        final account = context.read<SubAccountStatementBloc>().account;
        if (account == null) return const SizedBox.shrink();

        return Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 14.h),
          decoration: BoxDecoration(
            color: AppColors.bgSecondary,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12.h,
            children: [
              Row(
                children: [
                  ClientAvatar(name: account.name, size: 48),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2.h,
                      children: [
                        Text(
                          account.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextTheme.h4,
                        ),
                        Text(
                          AppFormat.phone(account.phoneNumber),
                          maxLines: 1,
                          textDirection: TextDirection.ltr,
                          style: AppTextTheme.caption,
                        ),
                      ],
                    ),
                  ),
                  ClientContactActions(
                    phoneNumber: account.phoneNumber,
                    size: 34,
                    onUnavailable: () => AppSnack.error(
                      context,
                      'common.app_not_installed'.tr(),
                    ),
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 6.h,
                      children: [
                        SubAccountOwnerChip(account: account),
                        Text(
                          'sub_accounts.balance'.tr(),
                          style: AppTextTheme.caption,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Flexible(
                    flex: 2,
                    child: SubAccountBalance(
                      balance: account.balance,
                      style: AppTextTheme.h2,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
