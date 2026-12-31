import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../clients/presentation/shared/client_avatar.dart';
import '../../../../../../clients/presentation/shared/client_contact_actions.dart';
import '../../../../../models/sub_account_model.dart';
import '../../../../shared/sub_account_dialogs.dart';
import '../../../../shared/sub_account_form_sheet.dart';
import '../../../../shared/sub_account_item_actions.dart';
import '../../../../shared/sub_account_widgets.dart';

/// كارت حساب فرعي: الاسم والموبايل (اتصال وواتساب)، و Chip المالك،
/// والرصيد بخط كبير ("عنده" / "له").
///
/// الضغط المطوّل (لو [canManage]) بيفتح تعديل / حذف — الحذف disabled لو
/// الرصيد مش صفر. محتاج `SubAccountActionsBloc` فوقه.
class SubAccountCard extends StatelessWidget {
  const SubAccountCard({
    super.key,
    required this.account,
    required this.onTap,
    this.canManage = false,
  });

  final SubAccount account;
  final VoidCallback onTap;
  final bool canManage;

  void _showActions(BuildContext context) => SubAccountItemActions.show(
    context,
    title: account.name,
    onEdit: () => SubAccountFormSheet.show(context, account: account),
    onDelete: () => SubAccountDialogs.deleteAccount(context, account),
    deleteDisabledReason: account.canDelete
        ? null
        : 'sub_accounts.zero_balance_first'.tr(),
  );

  @override
  Widget build(BuildContext context) {
    final a = account;

    return Material(
      color: AppColors.bgSecondary,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: onTap,
        onLongPress: canManage ? () => _showActions(context) : null,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10.h,
            children: [
              Row(
                children: [
                  ClientAvatar(name: a.name, size: 44),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          a.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextTheme.body1.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          AppFormat.phone(a.phoneNumber),
                          maxLines: 1,
                          textDirection: TextDirection.ltr,
                          style: AppTextTheme.caption,
                        ),
                      ],
                    ),
                  ),
                  ClientContactActions(
                    phoneNumber: a.phoneNumber,
                    size: 32,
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
                  Flexible(child: SubAccountOwnerChip(account: a)),
                  const Spacer(),
                  SizedBox(width: 8.w),
                  Flexible(
                    flex: 2,
                    child: SubAccountBalance(balance: a.balance),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
