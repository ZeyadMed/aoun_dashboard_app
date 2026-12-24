import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';

/// Chip حالة المخزن.
///
/// [status] النص الجاهز من `warehouses/summary` ("نشط" / "محدود" / "غير
/// نشط")، ومن غيره (تفاصيل من غير ملخص) بيتكتب نشط/غير نشط من [isActive].
/// "محدود" = نسبة البيع 90% أو أكتر.
class WarehouseStatusChip extends StatelessWidget {
  const WarehouseStatusChip({
    super.key,
    required this.isActive,
    this.status,
    this.soldPercent = 0,
  });

  final bool isActive;
  final String? status;
  final num soldPercent;

  @override
  Widget build(BuildContext context) {
    final label = (status == null || status!.isEmpty)
        ? (isActive ? 'warehouses.active' : 'warehouses.inactive').tr()
        : status!;

    final (color, background) = !isActive
        ? (AppColors.textSecondary, AppColors.bgTertiary)
        : soldPercent >= 90
        ? (AppColors.warning, AppColors.warningLight)
        : (AppColors.success, AppColors.successLight);

    return AppChip(label: label, color: color, background: background);
  }
}
