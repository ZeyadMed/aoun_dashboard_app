import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../suppliers/presentation/shared/supplier_stat_tile.dart';
import '../../../../../models/shareholder_model.dart';
import '../../../../shared/shareholder_styles.dart';

/// الاسم والموبايل والعنوان، و6 أرقام: رأس المال، ونسبة الملكية، والربح
/// المعلّق، والأرباح المستلمة، ونسبة الشركة، وخزنة رأس المال.
class ShareholderDetailsHeader extends StatelessWidget {
  const ShareholderDetailsHeader({super.key, required this.shareholder});

  final Shareholder shareholder;

  @override
  Widget build(BuildContext context) {
    final s = shareholder;
    final address = s.address;
    final notes = s.notes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            CircleAvatar(
              radius: 24.r,
              backgroundColor: AppColors.mainLight,
              child: Text(
                AppFormat.initial(s.name),
                style: AppTextTheme.h3.copyWith(color: AppColors.mainAppColor),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.h3,
                  ),
                  Text(
                    AppFormat.phone(s.phoneNumber),
                    textDirection: TextDirection.ltr,
                    style: AppTextTheme.caption,
                  ),
                  if (address != null)
                    Text(
                      address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.caption,
                    ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: 14.h),
        SupplierStatsGrid(
          tabletColumns: 3,
          tiles: [
            SupplierStatTile(
              label: 'shareholders.capital'.tr(),
              value: AppFormat.money(s.contributedAmount),
              icon: Icons.account_balance_wallet_outlined,
              emphasized: true,
            ),
            SupplierStatTile(
              label: 'shareholders.owned_percentage'.tr(),
              value: AppFormat.percent(s.ownedPercentage),
              icon: Icons.pie_chart_outline_rounded,
              color: AppColors.accentTeal,
            ),
            SupplierStatTile(
              label: 'shareholders.accrued_profit'.tr(),
              value: AppFormat.money(s.accruedProfit),
              icon: Icons.hourglass_bottom_rounded,
              color: profitColor(s.accruedProfit),
              emphasized: s.accruedProfit != 0,
            ),
            SupplierStatTile(
              label: 'shareholders.profit_received'.tr(),
              value: AppFormat.money(s.totalProfitReceived),
              icon: Icons.payments_outlined,
              color: AppColors.success,
            ),
            SupplierStatTile(
              label: 'shareholders.company_percentage'.tr(),
              value: AppFormat.percent(s.companyPercentage),
              icon: Icons.apartment_rounded,
              color: AppColors.info,
            ),
            SupplierStatTile(
              label: 'shareholders.capital_treasury'.tr(),
              value: s.capitalTreasuryName.isEmpty
                  ? '-'
                  : s.capitalTreasuryName,
              icon: Icons.account_balance_outlined,
              color: AppColors.textSecondary,
            ),
          ],
        ),
        if (notes != null) ...[
          SizedBox(height: 10.h),
          Text(
            notes,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption,
          ),
        ],
      ],
    );
  }
}
