import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../inventory/presentation/shared/inventory_card.dart';
import '../../../../../models/statement_models.dart';
import '../../../../shared/movement_icon.dart';
import '../../../../shared/shareholder_styles.dart';

/// سطر في كشف المساهم. التسوية بتفتح تفاصيلها، ورصيدها "—".
class StatementEntryTile extends StatelessWidget {
  const StatementEntryTile({super.key, required this.entry});

  final ShareholderStatementEntry entry;

  @override
  Widget build(BuildContext context) {
    final e = entry;
    final style = MovementStyle.ofEntry(e.type);
    final companyShare = e.companyShare;
    final shareholderShare = e.shareholderShare;
    final classification = e.classificationName;
    final notes = e.notes;

    return InventoryCard(
      onTap: e.isSettlement
          ? () => context.push(AppRouter.profitSettlementPath(e.id))
          : null,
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
                  e.typeLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.body2.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  [
                    AppFormat.date(e.date),
                    if (e.treasuryName.isNotEmpty) e.treasuryName,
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
                if (e.isSettlement &&
                    companyShare != null &&
                    shareholderShare != null)
                  Text(
                    'shareholders.settlement_split'.tr(
                      namedArgs: {
                        'company': AppFormat.number(companyShare),
                        'shareholder': AppFormat.number(shareholderShare),
                      },
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.caption.copyWith(
                      fontSize: 11.sp,
                      color: AppColors.info,
                    ),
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
                e.isSettlement
                    ? AppFormat.money(e.amount)
                    : signedMoney(e.signedAmount),
                style: AppTextTheme.body2.copyWith(
                  color: style.color,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                e.hasBalance
                    ? 'shareholders.balance_after'.tr(
                        namedArgs: {
                          'amount': AppFormat.number(e.capitalBalanceAfter),
                        },
                      )
                    : '—',
                style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
              ),
              if (e.isSettlement)
                Icon(
                  Icons.chevron_left_rounded,
                  size: 18.sp,
                  color: AppColors.textHint,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
