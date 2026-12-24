import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/widgets.dart';
import '../../models/purchase_invoice_model.dart';

/// Chip حالة فاتورة الشراء بنفس ألوان الداشبورد: مسودة رمادي، مؤكدة
/// برتقالي، مدفوعة جزئياً أزرق، مدفوعة أخضر، ملغية أحمر.
class PurchaseInvoiceStatusChip extends StatelessWidget {
  const PurchaseInvoiceStatusChip({super.key, required this.status});

  final PurchaseInvoiceStatus status;

  /// (لون النص، لون الخلفية).
  static (Color, Color) colorsOf(PurchaseInvoiceStatus status) =>
      switch (status) {
        PurchaseInvoiceStatus.pending => (
          AppColors.warning,
          AppColors.warningLight,
        ),
        PurchaseInvoiceStatus.partiallyPaid => (
          AppColors.info,
          AppColors.infoLight,
        ),
        PurchaseInvoiceStatus.paid => (AppColors.success, AppColors.successLight),
        PurchaseInvoiceStatus.cancelled => (
          AppColors.error,
          AppColors.errorLight,
        ),
        PurchaseInvoiceStatus.draft ||
        PurchaseInvoiceStatus.unknown => (
          AppColors.textSecondary,
          AppColors.bgTertiary,
        ),
      };

  @override
  Widget build(BuildContext context) {
    if (status == PurchaseInvoiceStatus.unknown) return const SizedBox.shrink();
    final (color, background) = colorsOf(status);
    return AppChip(label: status.label, color: color, background: background);
  }
}

/// Chip نوع الفاتورة: "مخزنية" أو "مباشرة".
class PurchaseInvoiceTypeChip extends StatelessWidget {
  const PurchaseInvoiceTypeChip({super.key, required this.isDirect});

  final bool isDirect;

  @override
  Widget build(BuildContext context) {
    return isDirect
        ? AppChip(
            label: 'purchase_invoices.type_direct'.tr(),
            icon: Icons.local_shipping_outlined,
            color: AppColors.warning,
            background: AppColors.warningLight,
          )
        : AppChip(
            label: 'purchase_invoices.type_stock'.tr(),
            icon: Icons.warehouse_outlined,
            color: AppColors.accentTeal,
            background: AppColors.tealLight,
          );
  }
}

/// Chip أحمر "متأخرة": تاريخ الاستحقاق فات ولسه فيه متبقي.
class PurchaseInvoiceOverdueChip extends StatelessWidget {
  const PurchaseInvoiceOverdueChip({super.key});

  @override
  Widget build(BuildContext context) {
    return AppChip(
      label: 'purchase_invoices.overdue'.tr(),
      icon: Icons.schedule,
      color: AppColors.error,
      background: AppColors.errorLight,
    );
  }
}
