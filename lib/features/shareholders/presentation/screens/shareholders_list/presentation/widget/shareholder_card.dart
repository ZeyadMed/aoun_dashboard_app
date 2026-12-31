import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../inventory/presentation/shared/inventory_card.dart';
import '../../../../../models/shareholder_model.dart';
import '../../../../shared/shareholder_styles.dart';
import 'ownership_bar.dart';

/// كارت مساهم: الاسم والموبايل و Chip نسبة الشركة، ورأس المال وتحته
/// نسبة الملكية، والربح المعلّق (أخضر / أحمر / رمادي).
class ShareholderCard extends StatelessWidget {
  const ShareholderCard({super.key, required this.shareholder});

  final Shareholder shareholder;

  @override
  Widget build(BuildContext context) {
    final s = shareholder;
    return InventoryCard(
      onTap: () =>
          context.push(AppRouter.shareholderDetailsPath(s.id), extra: s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20.r,
                backgroundColor: AppColors.mainLight,
                child: Text(
                  AppFormat.initial(s.name),
                  style: AppTextTheme.body1Bold.copyWith(
                    color: AppColors.mainAppColor,
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.body1.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      AppFormat.phone(s.phoneNumber),
                      maxLines: 1,
                      textDirection: TextDirection.ltr,
                      style: AppTextTheme.caption,
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              AppChip(
                label: 'shareholders.company_percentage_chip'.tr(
                  namedArgs: {
                    'percent': AppFormat.percent(s.companyPercentage),
                  },
                ),
                color: AppColors.accentTeal,
                background: AppColors.tealLight,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          OwnershipBar(
            label: 'shareholders.capital'.tr(),
            amount: s.contributedAmount,
            percentage: s.ownedPercentage,
          ),
          SizedBox(height: 10.h),
          Row(
            children: [
              Icon(
                Icons.hourglass_bottom_rounded,
                size: 14.sp,
                color: profitColor(s.accruedProfit),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: Text(
                  accruedProfitLabel(s.accruedProfit),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.caption.copyWith(
                    color: profitColor(s.accruedProfit),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
