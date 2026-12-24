import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/helpers/helpers.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../inventory/presentation/shared/inventory_card.dart';
import '../../models/profit_settlement_model.dart';

/// سطر مساهم في المعاينة أو التسوية أو رسملة الكل: الربح، ونصيب الشركة،
/// وصافي المساهم، والسند ورأس المال بعد الرسملة لو موجودين.
///
/// بيفتح تفاصيل المساهم لو [ProfitLine.hasShareholder].
class ProfitLineCard extends StatelessWidget {
  const ProfitLineCard({
    super.key,
    required this.line,
    this.shareLabel = 'shareholders.shareholder_share',
  });

  final ProfitLine line;

  /// مفتاح ترجمة عنوان صافي المساهم ("يضاف لرأس المال" في الرسملة).
  final String shareLabel;

  @override
  Widget build(BuildContext context) {
    final l = line;
    final contributed = l.contributedAmount;
    final percentage = l.percentage;
    final after = l.contributedAmountAfter;
    final treasury = l.capitalTreasuryName;

    final meta = [
      if (contributed != null)
        'shareholders.capital_value'.tr(
          namedArgs: {'amount': AppFormat.money(contributed)},
        ),
      if (percentage != null)
        'shareholders.ownership'.tr(
          namedArgs: {'percent': AppFormat.percent(percentage)},
        ),
      if (l.voucherNumber.isNotEmpty)
        'shareholders.voucher_no'.tr(namedArgs: {'number': l.voucherNumber}),
      ?treasury,
    ];

    return InventoryCard(
      onTap: l.hasShareholder
          ? () =>
                context.push(AppRouter.shareholderDetailsPath(l.shareholderId!))
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8.h,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.shareholderName.isEmpty ? '-' : l.shareholderName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.body1.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                AppFormat.money(l.amount),
                style: AppTextTheme.body2.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
          if (meta.isNotEmpty)
            Text(
              meta.join(' · '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
            ),
          Row(
            children: [
              Expanded(
                child: InventoryFigure(
                  label: 'shareholders.company_share_pct'.tr(
                    namedArgs: {
                      'percent': AppFormat.percent(l.companyPercentage),
                    },
                  ),
                  value: AppFormat.money(l.companyShare),
                  color: AppColors.info,
                ),
              ),
              Expanded(
                child: InventoryFigure(
                  label: shareLabel.tr(),
                  value: AppFormat.money(l.shareholderShare),
                  color: AppColors.success,
                ),
              ),
              if (after != null)
                Expanded(
                  child: InventoryFigure(
                    label: 'shareholders.capital_after'.tr(),
                    value: AppFormat.money(after),
                    color: AppColors.violet,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
