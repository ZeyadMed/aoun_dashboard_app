import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../inventory/presentation/shared/inventory_card.dart';
import '../../../../../models/profit_settlement_model.dart';
import '../../../../shared/movement_icon.dart';
import '../../../../shared/shareholder_styles.dart';

/// تسوية في السجل: التاريخ، والخزنة، وعدد المساهمين، والإجمالي.
class SettlementCard extends StatelessWidget {
  const SettlementCard({super.key, required this.settlement});

  final SettlementSummary settlement;

  @override
  Widget build(BuildContext context) {
    final s = settlement;
    final notes = s.notes;
    return InventoryCard(
      onTap: () => context.push(AppRouter.profitSettlementPath(s.id)),
      child: Row(
        children: [
          const MovementIcon(style: MovementStyle.distribution),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'shareholders.settlement_no'.tr(namedArgs: {'id': '${s.id}'}),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.body2.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  [
                    AppFormat.date(s.settlementDate),
                    if (s.profitsTreasuryName.isNotEmpty) s.profitsTreasuryName,
                    'shareholders.shareholders_count'.tr(
                      namedArgs: {'count': '${s.shareholdersCount}'},
                    ),
                  ].join(' · '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                ),
                if (notes != null)
                  Text(
                    notes,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                  ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Text(
            AppFormat.money(s.totalAmount),
            style: AppTextTheme.body2.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.success,
            ),
          ),
        ],
      ),
    );
  }
}
