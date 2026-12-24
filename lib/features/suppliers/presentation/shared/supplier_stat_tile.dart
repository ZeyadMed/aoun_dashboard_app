import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';

/// كارت رقم صغير (إجمالي المشتريات، المدفوع، المتبقي...).
///
/// الارتفاع بيتحدد من المحتوى (مش رقم ثابت) عشان يفضل مظبوط على التابلت.
class SupplierStatTile extends StatelessWidget {
  const SupplierStatTile({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.color,
    this.emphasized = false,
  });

  /// نص مترجم جاهز.
  final String label;
  final String value;
  final IconData icon;
  final Color? color;

  /// الكارت الأهم (المتبقي) — خط أكبر وخلفية ملوّنة.
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? AppColors.mainAppColor;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: emphasized ? color.withValues(alpha: 0.08) : AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: emphasized ? color.withValues(alpha: 0.4) : AppColors.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, size: 16.sp, color: color),
              SizedBox(width: 6.w),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.caption,
                ),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              maxLines: 1,
              style: (emphasized ? AppTextTheme.h3 : AppTextTheme.h4).copyWith(
                color: emphasized ? color : AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// كروت [SupplierStatTile] في Grid: عمودين على الموبايل، و[tabletColumns]
/// على التابلت. الكارت الأخير ممكن ياخد السطر كله ([wideLast]).
class SupplierStatsGrid extends StatelessWidget {
  const SupplierStatsGrid({
    super.key,
    required this.tiles,
    this.tabletColumns = 4,
    this.wideLast = false,
  });

  final List<Widget> tiles;
  final int tabletColumns;
  final bool wideLast;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 600 ? tabletColumns : 2;
        final spacing = 10.w;
        final width = (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: 10.h,
          children: [
            for (var i = 0; i < tiles.length; i++)
              SizedBox(
                width: wideLast && i == tiles.length - 1 && columns == 2
                    ? constraints.maxWidth
                    : width,
                child: tiles[i],
              ),
          ],
        );
      },
    );
  }
}
