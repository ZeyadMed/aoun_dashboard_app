part of '../widgets.dart';

/// سطر في [AppInfoCard]: أيقونة، عنوان صغير، والقيمة تحته.
class AppInfoRowData {
  const AppInfoRowData(
    this.icon,
    this.label,
    this.value, {
    this.isLtr = false,
    this.valueColor,
  });

  final IconData icon;

  /// نص مترجم جاهز.
  final String label;
  final String value;

  /// الأرقام والإيميل بتتقري من الشمال لليمين.
  final bool isLtr;

  /// لون مختلف للقيمة (مبلغ بالسالب مثلاً).
  final Color? valueColor;
}

/// كارت بيانات: سطور [AppInfoRowData] بينها فواصل.
class AppInfoCard extends StatelessWidget {
  const AppInfoCard({super.key, required this.rows});

  final List<AppInfoRowData> rows;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            _AppInfoRow(data: rows[i]),
            if (i < rows.length - 1)
              Divider(height: 1, indent: 14.w, endIndent: 14.w),
          ],
        ],
      ),
    );
  }
}

class _AppInfoRow extends StatelessWidget {
  const _AppInfoRow({required this.data});

  final AppInfoRowData data;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(data.icon, size: 18.sp, color: AppColors.textHint),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data.label, style: AppTextTheme.caption),
                SizedBox(height: 2.h),
                // `SelectableText` عشان الأرقام (الرقم القومي، رقم الفاتورة...)
                // تتنسخ.
                SelectableText(
                  data.value,
                  textDirection: data.isLtr ? TextDirection.ltr : null,
                  style: AppTextTheme.body2.copyWith(
                    fontWeight: FontWeight.w500,
                    color: data.valueColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
