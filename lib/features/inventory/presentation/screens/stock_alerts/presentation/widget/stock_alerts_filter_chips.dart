import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/stock_alert_model.dart';
import '../../../../shared/stock_level_chip.dart';

/// Chips الفلترة: الكل، نافد، حرج، مراقبة.
///
/// ⚠️ الأرقام **منفصلة** مش التراكمية بتاعة السيرفر (شوف
/// [StockAlertsSummary.countOf]).
class StockAlertsFilterChips extends StatelessWidget {
  const StockAlertsFilterChips({
    super.key,
    required this.summary,
    required this.selected,
    required this.onSelected,
  });

  final StockAlertsSummary summary;

  /// `null` = الكل.
  final StockLevel? selected;
  final ValueChanged<StockLevel?> onSelected;

  static const _levels = [
    StockLevel.outOfStock,
    StockLevel.critical,
    StockLevel.needsMonitoring,
  ];

  @override
  Widget build(BuildContext context) {
    final hPadding = context.contentHorizontalPadding(16.w);
    return SizedBox(
      height: 44.h,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsetsDirectional.only(start: hPadding, end: hPadding),
        children: [
          _Chip(
            label: 'stock_alerts.all'.tr(),
            count: summary.monitoringCount,
            selected: selected == null,
            color: AppColors.mainAppColor,
            background: AppColors.mainLight,
            onTap: () => onSelected(null),
          ),
          for (final level in _levels) ...[
            SizedBox(width: 8.w),
            Builder(
              builder: (context) {
                final (color, background) = StockLevelColors.of(level);
                return _Chip(
                  label: level.label,
                  count: summary.countOf(level),
                  selected: selected == level,
                  color: color,
                  background: background,
                  onTap: () => onSelected(level),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.count,
    required this.selected,
    required this.color,
    required this.background,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final Color color;
  final Color background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ChoiceChip(
        selected: selected,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        backgroundColor: AppColors.bgSecondary,
        selectedColor: background,
        side: BorderSide(color: selected ? color : AppColors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        label: Text(
          '$label ($count)',
          maxLines: 1,
          style: AppTextTheme.caption.copyWith(
            color: selected ? color : AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
