import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';

/// Chip فلتر بيفتح اختيار — ملوّنة لو الفلتر شغّال، ولو [onClear] موجود
/// وهي شغّالة بيظهر زرار مسح.
class SupplierFilterChip extends StatelessWidget {
  const SupplierFilterChip({
    super.key,
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
    this.onClear,
  });

  final IconData icon;

  /// نص مترجم جاهز.
  final String label;
  final bool active;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.mainAppColor : AppColors.textSecondary;
    return InputChip(
      selected: active,
      showCheckmark: false,
      onPressed: onTap,
      onDeleted: active ? onClear : null,
      deleteIcon: Icon(Icons.close, size: 16.sp, color: color),
      selectedColor: AppColors.mainLight,
      backgroundColor: AppColors.bgSecondary,
      side: BorderSide(color: active ? AppColors.mainAppColor : AppColors.border),
      avatar: Icon(icon, size: 16.sp, color: color),
      label: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 170.w),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.caption.copyWith(
            color: color,
            fontWeight: active ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
