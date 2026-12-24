import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/extensions.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../contracts/models/lookup_models.dart';

/// بيسأل: "فاتورة مخزنية" ولا "فاتورة مباشرة"، وبيفتح الفورم.
///
/// [supplier] بيتحدد مسبقاً في الفورم (من كشف المورد).
abstract final class NewPurchaseInvoiceSheet {
  const NewPurchaseInvoiceSheet._();

  static Future<void> show(BuildContext context, {LookupItem? supplier}) async {
    final direct = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      builder: (sheetContext) => ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: sheetContext.isTablet ? 600 : double.infinity,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.only(bottom: 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppSheetHeader(title: 'purchase_invoices.new_title'.tr()),
              _TypeTile(
                icon: Icons.warehouse_outlined,
                color: AppColors.accentTeal,
                background: AppColors.tealLight,
                title: 'purchase_invoices.new_stock'.tr(),
                subtitle: 'purchase_invoices.new_stock_sub'.tr(),
                onTap: () => Navigator.of(sheetContext).pop(false),
              ),
              _TypeTile(
                icon: Icons.local_shipping_outlined,
                color: AppColors.warning,
                background: AppColors.warningLight,
                title: 'purchase_invoices.new_direct'.tr(),
                subtitle: 'purchase_invoices.new_direct_sub'.tr(),
                onTap: () => Navigator.of(sheetContext).pop(true),
              ),
            ],
          ),
        ),
      ),
    );
    if (direct == null || !context.mounted) return;

    await context.push(
      AppRouter.purchaseInvoiceCreatePath(
        direct: direct,
        supplierId: supplier?.id,
      ),
      extra: supplier,
    );
  }
}

class _TypeTile extends StatelessWidget {
  const _TypeTile({
    required this.icon,
    required this.color,
    required this.background,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final Color background;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      leading: Container(
        width: 44.r,
        height: 44.r,
        decoration: BoxDecoration(color: background, shape: BoxShape.circle),
        child: Icon(icon, size: 22.sp, color: color),
      ),
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextTheme.body1.copyWith(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(
        subtitle,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: AppTextTheme.caption,
      ),
      trailing: Icon(Icons.chevron_left, size: 22.sp, color: AppColors.textHint),
    );
  }
}
