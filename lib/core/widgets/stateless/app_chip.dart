part of '../widgets.dart';

/// Chip صغيرة بلون خلفية فاتح ونص بلون أغمق — الأساس لكل الـ badges.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    required this.color,
    required this.background,
    this.icon,
  });

  final String label;
  final Color color;
  final Color background;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12.sp, color: color),
            SizedBox(width: 4.w),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.caption.copyWith(
                color: color,
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Chip حالة العقد — بتستخدمها شاشات العملاء والعقود.
class ContractStatusChip extends StatelessWidget {
  const ContractStatusChip({super.key, required this.status});

  final ContractStatus status;

  /// (لون النص، لون الخلفية) — كشف الحساب الـ PDF بيستخدمهم برضه.
  static (Color, Color) colorsOf(ContractStatus status) => switch (status) {
        ContractStatus.active => (AppColors.success, AppColors.successLight),
        ContractStatus.completed => (AppColors.info, AppColors.infoLight),
        ContractStatus.cancelled ||
        ContractStatus.unknown =>
          (AppColors.textSecondary, AppColors.bgTertiary),
      };

  @override
  Widget build(BuildContext context) {
    if (status == ContractStatus.unknown) return const SizedBox.shrink();

    final (color, background) = colorsOf(status);
    return AppChip(label: status.label, color: color, background: background);
  }
}

/// Chip نوع الدفع (كاش / آجل) — بتستخدمها شاشات العملاء والعقود.
class PaymentTypeChip extends StatelessWidget {
  const PaymentTypeChip({super.key, required this.type});

  final PaymentType type;

  @override
  Widget build(BuildContext context) {
    if (type == PaymentType.unknown) return const SizedBox.shrink();

    return AppChip(
      label: type.label,
      color: type.isCash ? AppColors.accentTeal : AppColors.mainAppColor,
      background: type.isCash ? AppColors.tealLight : AppColors.mainLight,
    );
  }
}

/// Chip "مباشر" للعقد اللي مش من المخزن.
class DirectContractChip extends StatelessWidget {
  const DirectContractChip({super.key});

  @override
  Widget build(BuildContext context) {
    return AppChip(
      label: 'contracts.direct'.tr(),
      icon: Icons.local_shipping_outlined,
      color: AppColors.warning,
      background: AppColors.warningLight,
    );
  }
}
