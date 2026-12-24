import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/finance_entry_model.dart';

/// (لون النص، لون الخلفية): أحمر للمصروفات وأخضر للإيرادات.
(Color, Color) financeKindColors(FinanceKind kind) => kind.isExpense
    ? (AppColors.error, AppColors.errorLight)
    : (AppColors.success, AppColors.successLight);

/// كارت الإجمالي فوق الليستة.
///
/// ⚠️ [total] إجمالي **كل** المصروفات/الإيرادات من السيرفر ومش بيتأثر
/// بالفلاتر — مكتوب كده تحت الرقم. [count] عدد نتايج الفلاتر الحالية.
class FinanceTotalCard extends StatelessWidget {
  const FinanceTotalCard({
    super.key,
    required this.kind,
    required this.total,
    this.count,
  });

  final FinanceKind kind;

  /// `null` لسه بيتحمّل.
  final num? total;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final (color, background) = financeKindColors(kind);
    final total = this.total;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10.r),
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              kind.isExpense ? Icons.north_east : Icons.south_west,
              size: 22.sp,
              color: color,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kind.key('total').tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.body2.copyWith(color: color),
                ),
                SizedBox(height: 4.h),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    total == null ? '-' : AppFormat.money(total),
                    maxLines: 1,
                    style: AppTextTheme.h3.copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  kind.key('total_hint').tr(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                ),
                if (count != null) ...[
                  SizedBox(height: 2.h),
                  Text(
                    'finance.results_count'.tr(
                      namedArgs: {'count': AppFormat.integer(count)},
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.caption.copyWith(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
