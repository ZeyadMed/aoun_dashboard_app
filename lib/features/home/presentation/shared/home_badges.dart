import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../models/due_installment_model.dart';
import '../../models/top_client_model.dart';

/// Chip حالة القسط المستحق: متأخر أحمر، مستحق النهارده برتقالي، قريب أزرق.
///
/// النص نفسه جاي جاهز من السيرفر (`statusText`)، واللون بس من عندنا.
class DueInstallmentStatusChip extends StatelessWidget {
  const DueInstallmentStatusChip({
    super.key,
    required this.status,
    required this.label,
  });

  final DueInstallmentStatus status;
  final String label;

  @override
  Widget build(BuildContext context) {
    if (label.isEmpty) return const SizedBox.shrink();

    final (color, background) = switch (status) {
      DueInstallmentStatus.late => (AppColors.error, AppColors.errorLight),
      DueInstallmentStatus.due => (AppColors.warning, AppColors.warningLight),
      DueInstallmentStatus.soon => (AppColors.info, AppColors.infoLight),
      DueInstallmentStatus.unknown => (
          AppColors.textSecondary,
          AppColors.bgTertiary,
        ),
    };
    return AppChip(label: label, color: color, background: background);
  }
}

/// Chip حالة العميل في "أفضل العملاء" — نفس منطق ألوان التقييم:
/// منتظم أخضر، جيد أزرق، متأخر أحمر.
class TopClientStatusChip extends StatelessWidget {
  const TopClientStatusChip({
    super.key,
    required this.status,
    required this.label,
  });

  final TopClientStatus status;
  final String label;

  @override
  Widget build(BuildContext context) {
    if (label.isEmpty) return const SizedBox.shrink();

    final (color, background) = switch (status) {
      TopClientStatus.regular => (AppColors.success, AppColors.successLight),
      TopClientStatus.good => (AppColors.info, AppColors.infoLight),
      TopClientStatus.late => (AppColors.error, AppColors.errorLight),
      TopClientStatus.unknown => (
          AppColors.textSecondary,
          AppColors.bgTertiary,
        ),
    };
    return AppChip(label: label, color: color, background: background);
  }
}
