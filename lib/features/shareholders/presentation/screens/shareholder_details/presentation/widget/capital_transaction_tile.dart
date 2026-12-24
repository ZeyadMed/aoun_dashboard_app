import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../inventory/presentation/shared/inventory_card.dart';
import '../../../../../models/capital_transaction_model.dart';
import '../../../../../models/shareholder_model.dart';
import '../../../../shared/capital_movement_sheet.dart';
import '../../../../shared/logic/shareholder_actions_bloc.dart';
import '../../../../shared/movement_icon.dart';
import '../../../../shared/sheet_frame.dart';
import '../../../../shared/shareholder_styles.dart';

/// صف حركة رأس مال: الأيقونة (↓ إيداع، ↑ سحب، ★ رسملة)، والمبلغ بالإشارة،
/// والرصيد بعد الحركة. الإيداع والسحب بيتعدّلوا ويتحذفوا بالضغط.
class CapitalTransactionTile extends StatelessWidget {
  const CapitalTransactionTile({
    super.key,
    required this.transaction,
    required this.shareholder,
  });

  final CapitalTransaction transaction;
  final Shareholder shareholder;

  Future<void> _openActions(BuildContext context) async {
    final tx = transaction;
    final action = await EntryActionsSheet.show(
      context,
      title: '${tx.direction.label} ${AppFormat.money(tx.amount)}',
      subtitle: AppFormat.date(tx.date),
      editLabel: 'shareholders.edit_movement'.tr(),
      deleteLabel: 'shareholders.delete_movement'.tr(),
    );
    if (action == null || !context.mounted) return;

    switch (action) {
      case EntryAction.edit:
        await CapitalMovementSheet.showForShareholder(
          context,
          shareholder: shareholder,
          transaction: tx,
        );
      case EntryAction.delete:
        final bloc = context.read<ShareholderActionsBloc>();
        final confirmed = await AppConfirmDialog.show(
          context,
          title: 'shareholders.delete_movement'.tr(),
          message:
              (tx.direction == CapitalDirection.withdrawal
                      ? 'shareholders.delete_withdrawal_body'
                      : 'shareholders.delete_deposit_body')
                  .tr(namedArgs: {'amount': AppFormat.money(tx.amount)}),
          confirmLabel: 'common.delete'.tr(),
        );
        if (confirmed) {
          bloc.add(DeleteCapitalTransactionEvent(shareholder.id, tx.id));
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tx = transaction;
    final style = MovementStyle.ofDirection(tx.direction);
    final canChange =
        tx.isEditable && getIt<PermissionsService>().canEditShareholders;
    final classification = tx.classificationName;
    final notes = tx.notes;

    return InventoryCard(
      onTap: canChange ? () => _openActions(context) : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MovementIcon(style: style),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.direction.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.body2.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  [
                    AppFormat.date(tx.date),
                    if (tx.treasuryName.isNotEmpty) tx.treasuryName,
                    if (tx.voucherNumber.isNotEmpty)
                      'shareholders.voucher_no'.tr(
                        namedArgs: {'number': tx.voucherNumber},
                      ),
                  ].join(' · '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                ),
                if (classification != null) ...[
                  SizedBox(height: 4.h),
                  AppChip(
                    label: classification,
                    icon: Icons.category_outlined,
                    color: AppColors.textSecondary,
                    background: AppColors.bgTertiary,
                  ),
                ],
                if (notes != null) ...[
                  SizedBox(height: 4.h),
                  Text(
                    notes,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                signedMoney(tx.signedAmount),
                style: AppTextTheme.body2.copyWith(
                  color: style.color,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'shareholders.balance_after'.tr(
                  namedArgs: {'amount': AppFormat.number(tx.balanceAfter)},
                ),
                style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
              ),
              if (canChange)
                Icon(Icons.more_horiz, size: 18.sp, color: AppColors.textHint),
            ],
          ),
        ],
      ),
    );
  }
}
