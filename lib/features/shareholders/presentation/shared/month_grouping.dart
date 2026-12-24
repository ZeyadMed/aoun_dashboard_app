import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/helpers/helpers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';

/// صف في ليستة متجمّعة بالشهر: يا عنوان شهر يا عنصر.
sealed class MonthRow<T> {
  const MonthRow();
}

class MonthHeaderRow<T> extends MonthRow<T> {
  const MonthHeaderRow(this.month);

  /// أول يوم في الشهر، و`null` للحركات من غير تاريخ.
  final DateTime? month;
}

class MonthItemRow<T> extends MonthRow<T> {
  const MonthItemRow(this.item);

  final T item;
}

/// بيحط عنوان قبل أول حركة في كل شهر. الحركات جاية مترتبة من السيرفر.
List<MonthRow<T>> groupByMonth<T>(
  List<T> items,
  DateTime? Function(T item) dateOf,
) {
  final rows = <MonthRow<T>>[];
  Object? lastKey = const Object();
  for (final item in items) {
    final date = dateOf(item);
    final month = date == null ? null : DateTime(date.year, date.month);
    if (month != lastKey) {
      rows.add(MonthHeaderRow<T>(month));
      lastKey = month;
    }
    rows.add(MonthItemRow<T>(item));
  }
  return rows;
}

/// عنوان الشهر: "ديسمبر 2026".
class MonthHeader extends StatelessWidget {
  const MonthHeader({super.key, required this.month});

  final DateTime? month;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsetsDirectional.only(top: 6.h, bottom: 2.h),
      child: Row(
        children: [
          Icon(
            Icons.calendar_month_outlined,
            size: 14.sp,
            color: AppColors.mainAppColor,
          ),
          SizedBox(width: 6.w),
          Expanded(
            child: Text(
              AppFormat.monthYear(month),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.captionBold.copyWith(
                color: AppColors.mainAppColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
