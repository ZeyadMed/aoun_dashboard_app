import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../inventory/presentation/shared/inventory_card.dart';
import '../../../../../models/statement_models.dart';
import '../../../../shared/capital_movement_sheet.dart';
import '../../../../shared/logic/shareholder_actions_bloc.dart';
import '../../../../shared/movement_icon.dart';
import '../../../../shared/shareholder_styles.dart';
import 'company_entry_title.dart';

/// حركة في كشف الشركة. الحركات القابلة للتعديل بتتسحب: للبداية = تعديل،
/// وللنهاية = حذف (مع `?source=`). التسوية بتفتح تفاصيلها.
class CompanyEntryTile extends StatelessWidget {
  const CompanyEntryTile({
    super.key,
    required this.entry,
    required this.canEdit,
  });

  final CompanyStatementEntry entry;
  final bool canEdit;

  Future<bool> _onSwipe(BuildContext context, DismissDirection dir) async {
    if (dir == DismissDirection.startToEnd) {
      await CapitalMovementSheet.showForCompany(context, entry: entry);
      return false;
    }
    final actions = context.read<ShareholderActionsBloc>();
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'shareholders.delete_movement'.tr(),
      message:
          (entry.isIncoming
                  ? 'shareholders.delete_deposit_body'
                  : 'shareholders.delete_withdrawal_body')
              .tr(namedArgs: {'amount': AppFormat.money(entry.amount)}),
      confirmLabel: 'common.delete'.tr(),
    );
    if (confirmed) {
      actions.add(DeleteCompanyTransactionEvent(entry.id, entry.source));
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final tile = _Content(entry: entry);
    if (!canEdit || !entry.isEditable) return tile;

    final radius = BorderRadius.circular(14.r);
    return Dismissible(
      key: ValueKey('company-${entry.source.apiValue}-${entry.id}'),
      confirmDismiss: (dir) => _onSwipe(context, dir),
      background: _SwipeBackground(
        color: AppColors.info,
        icon: Icons.edit_outlined,
        label: 'common.edit'.tr(),
        alignment: AlignmentDirectional.centerStart,
        radius: radius,
      ),
      secondaryBackground: _SwipeBackground(
        color: AppColors.error,
        icon: Icons.delete_outline,
        label: 'common.delete'.tr(),
        alignment: AlignmentDirectional.centerEnd,
        radius: radius,
      ),
      child: tile,
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.entry});

  final CompanyStatementEntry entry;

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final style = e.isIncoming
        ? MovementStyle.deposit
        : MovementStyle.withdrawal;
    final settlementId = e.settlementId;
    final classification = e.source == CompanyEntrySource.transfer
        ? null
        : e.classificationName;
    final notes = e.notes;

    return InventoryCard(
      onTap: settlementId == null
          ? null
          : () => context.push(AppRouter.profitSettlementPath(settlementId)),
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
                  companyEntryTitle(e),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.body2.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  [
                    AppFormat.date(e.date),
                    if (e.counterpartyTreasuryName.isNotEmpty &&
                        !e.referenceType.isTransfer)
                      e.counterpartyTreasuryName,
                    if (e.voucherNumber.isNotEmpty)
                      'shareholders.voucher_no'.tr(
                        namedArgs: {'number': e.voucherNumber},
                      ),
                    ?classification,
                  ].join(' · '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                ),
                if (notes != null)
                  Text(
                    notes,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                  ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                signedMoney(e.signedAmount),
                style: AppTextTheme.body2.copyWith(
                  color: style.color,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'shareholders.balance_after'.tr(
                  namedArgs: {'amount': AppFormat.number(e.balanceAfter)},
                ),
                style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  const _SwipeBackground({
    required this.color,
    required this.icon,
    required this.label,
    required this.alignment,
    required this.radius,
  });

  final Color color;
  final IconData icon;
  final String label;
  final AlignmentGeometry alignment;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: alignment,
      padding: EdgeInsets.symmetric(horizontal: 18.w),
      decoration: BoxDecoration(color: color, borderRadius: radius),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6.w,
        children: [
          Icon(icon, color: AppColors.whiteColor, size: 20.sp),
          Text(
            label,
            style: AppTextTheme.body2.copyWith(color: AppColors.whiteColor),
          ),
        ],
      ),
    );
  }
}
