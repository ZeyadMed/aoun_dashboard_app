import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';

/// SegmentedButton لنوع الخزنة: رئيسية / مندوب / بنك بس
/// ([TreasuryType.selectable]) — خزن الأرباح متتعرضش أبداً كخيار.
class TreasuryTypeSelector extends StatelessWidget {
  const TreasuryTypeSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final TreasuryType selected;
  final ValueChanged<TreasuryType> onChanged;

  static IconData _icon(TreasuryType type) => switch (type) {
    TreasuryType.subRepresentative => Icons.badge_outlined,
    TreasuryType.bank => Icons.account_balance,
    _ => Icons.account_balance_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<TreasuryType>(
      expandedInsets: EdgeInsets.zero,
      showSelectedIcon: false,
      selected: {selected},
      onSelectionChanged: (set) => onChanged(set.first),
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: AppColors.mainLight,
        selectedForegroundColor: AppColors.mainAppColor,
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 8.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.r),
        ),
      ),
      segments: [
        for (final type in TreasuryType.selectable)
          ButtonSegment<TreasuryType>(
            value: type,
            icon: Icon(_icon(type), size: 16.sp),
            label: Text(
              type.label,
              maxLines: 1,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.caption.copyWith(fontSize: 12.sp),
            ),
          ),
      ],
    );
  }
}
