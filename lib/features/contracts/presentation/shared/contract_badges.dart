import 'package:flutter/material.dart';

import '../../../../core/enum/app_enums.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';

/// Chip حالة القسط: مدفوع أخضر، متأخر أحمر، جزئي برتقالي، قادم رمادي.
class InstallmentStatusChip extends StatelessWidget {
  const InstallmentStatusChip({super.key, required this.status});

  final InstallmentStatus status;

  /// (لون النص، لون الخلفية) — كشف الحساب الـ PDF بيستخدمهم برضه.
  static (Color, Color) colorsOf(InstallmentStatus status) => switch (status) {
        InstallmentStatus.paid => (AppColors.success, AppColors.successLight),
        InstallmentStatus.overdue => (AppColors.error, AppColors.errorLight),
        InstallmentStatus.partial => (
            AppColors.warning,
            AppColors.warningLight,
          ),
        InstallmentStatus.upcoming ||
        InstallmentStatus.unknown =>
          (AppColors.textSecondary, AppColors.bgTertiary),
      };

  @override
  Widget build(BuildContext context) {
    final (color, background) = colorsOf(status);
    return AppChip(label: status.label, color: color, background: background);
  }
}

/// Chip حالة طلب العميل.
class ClientOrderStatusChip extends StatelessWidget {
  const ClientOrderStatusChip({super.key, required this.status});

  final ClientOrderStatus status;

  @override
  Widget build(BuildContext context) {
    final (color, background) = switch (status) {
      ClientOrderStatus.pending => (AppColors.warning, AppColors.warningLight),
      ClientOrderStatus.accepted => (AppColors.success, AppColors.successLight),
      ClientOrderStatus.rejected => (AppColors.error, AppColors.errorLight),
    };

    return AppChip(label: status.label, color: color, background: background);
  }
}

/// Chip طريقة الدفع في طلب العميل (كاش / تقسيط / مختلط).
class OrderPaymentMethodChip extends StatelessWidget {
  const OrderPaymentMethodChip({super.key, required this.method});

  final OrderPaymentMethod method;

  @override
  Widget build(BuildContext context) {
    if (method == OrderPaymentMethod.unknown) return const SizedBox.shrink();

    final (color, background) = switch (method) {
      OrderPaymentMethod.cash => (AppColors.accentTeal, AppColors.tealLight),
      OrderPaymentMethod.installment => (
          AppColors.mainAppColor,
          AppColors.mainLight,
        ),
      _ => (AppColors.info, AppColors.infoLight),
    };

    return AppChip(label: method.label, color: color, background: background);
  }
}
