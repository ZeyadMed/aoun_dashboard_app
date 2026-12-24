import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';

/// سطر تفاصيل جوه بند في فحص التوازن.
class BalanceLine {
  const BalanceLine({
    required this.title,
    required this.amount,
    this.subtitle,
    this.highlighted = false,
    this.icon,
  });

  /// نص جاهز للعرض.
  final String title;
  final double amount;
  final String? subtitle;

  /// سطر مميّز ("الشركة" في رأس المال، أو "الإجمالي" في معادلة الأرباح).
  final bool highlighted;
  final IconData? icon;
}

/// بند قابل للفتح: العنوان والإجمالي، والتفاصيل جوّاه.
class BalanceSection extends StatelessWidget {
  const BalanceSection({
    super.key,
    required this.icon,
    required this.title,
    required this.total,
    required this.lines,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final double total;
  final String? subtitle;
  final List<BalanceLine> lines;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: EdgeInsetsDirectional.symmetric(horizontal: 14.w),
        childrenPadding: EdgeInsets.only(bottom: 8.h),
        leading: Icon(icon, size: 22.sp, color: AppColors.mainAppColor),
        title: Row(
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            SizedBox(width: 8.w),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  AppFormat.money(total),
                  style: AppTextTheme.body2.copyWith(
                    fontWeight: FontWeight.bold,
                    color: total < 0 ? AppColors.error : AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),
        subtitle: subtitle == null
            ? null
            : Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.caption,
              ),
        children: [
          const Divider(height: 1, color: AppColors.border),
          if (lines.isEmpty)
            Padding(
              padding: EdgeInsets.all(14.w),
              child: Text(
                'home.balance.empty_details'.tr(),
                style: AppTextTheme.caption,
              ),
            )
          else
            for (final line in lines) _BalanceLineTile(line: line),
        ],
      ),
    );
  }
}

class _BalanceLineTile extends StatelessWidget {
  const _BalanceLineTile({required this.line});

  final BalanceLine line;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: line.highlighted ? AppColors.mainLight : null,
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      child: Row(
        children: [
          if (line.icon != null) ...[
            Icon(line.icon, size: 16.sp, color: AppColors.mainAppColor),
            SizedBox(width: 8.w),
          ],
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.body2.copyWith(
                    fontWeight:
                        line.highlighted ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                if (line.subtitle != null)
                  Text(
                    line.subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.caption,
                  ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Flexible(
            flex: 2,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                AppFormat.money(line.amount),
                style: AppTextTheme.body2.copyWith(
                  fontWeight:
                      line.highlighted ? FontWeight.bold : FontWeight.w500,
                  color:
                      line.amount < 0 ? AppColors.error : AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// سطر الإجمالي في آخر كل تبويب.
class BalanceTotalRow extends StatelessWidget {
  const BalanceTotalRow({super.key, required this.title, required this.total});

  final String title;
  final double total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: AppColors.mainAppColor,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: AppTextTheme.body1.copyWith(
                color: AppColors.whiteColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                AppFormat.money(total),
                style: AppTextTheme.h3.copyWith(color: AppColors.whiteColor),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ليستة البنود بتاعة تبويب، والإجمالي في آخرها.
class BalanceTabList extends StatelessWidget {
  const BalanceTabList({
    super.key,
    required this.sections,
    required this.totalTitle,
    required this.total,
    required this.onRefresh,
  });

  final List<Widget> sections;
  final String totalTitle;
  final double total;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(vertical: 16.h),
        children: [
          for (final section in sections) ...[
            section,
            SizedBox(height: 10.h),
          ],
          SizedBox(height: 6.h),
          BalanceTotalRow(title: totalTitle, total: total),
        ],
      ),
    );
  }
}
