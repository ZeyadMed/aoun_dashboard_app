import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/inventory_model.dart';
import '../../../../shared/stock_level_chip.dart';

/// تفاصيل صف الجرد: الكميات، والأسعار والهامش، والقيم، وملاحظات فواتير
/// الشراء.
///
/// سعر الشراء هنا = متوسط تكلفة الموجود في المخزن ده (FIFO)، مش سعر
/// الكتالوج. للمندوب: المتاح والقيمة رصيد المخزن كله.
abstract final class InventoryRowSheet {
  const InventoryRowSheet._();

  static Future<void> show(BuildContext context, InventoryRow row) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => _RowDetails(row: row),
      );
}

class _RowDetails extends StatelessWidget {
  const _RowDetails({required this.row});

  final InventoryRow row;

  @override
  Widget build(BuildContext context) {
    final isRep = getIt<PermissionsService>().isInventoryScopedToRepresentative;
    final notes = row.notesList;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: context.screenHeight * 0.85),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: context.isTablet ? 600 : double.infinity,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSheetHeader(
                title: row.productName,
                subtitle: row.warehouseName,
                trailing: QuantityChip(quantity: row.availableQuantity),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsetsDirectional.fromSTEB(16.w, 0, 16.w, 20.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 14.h,
                    children: [
                      if (isRep) _RepNote(),
                      _Section(
                        title: 'inventory.row_quantities'.tr(),
                        rows: [
                          (
                            'inventory.purchased'.tr(),
                            AppFormat.number(row.purchasedQuantity),
                            null,
                          ),
                          (
                            'inventory.sold'.tr(),
                            AppFormat.number(row.soldQuantity),
                            null,
                          ),
                          (
                            'inventory.available'.tr(),
                            AppFormat.number(row.availableQuantity),
                            null,
                          ),
                        ],
                      ),
                      _Section(
                        title: 'inventory.row_prices'.tr(),
                        rows: [
                          (
                            'inventory.avg_cost'.tr(),
                            AppFormat.money(row.purchasePrice),
                            null,
                          ),
                          (
                            'inventory.selling_price'.tr(),
                            AppFormat.money(row.sellingPrice),
                            null,
                          ),
                          (
                            'inventory.margin'.tr(),
                            AppFormat.percent(row.marginPercent),
                            null,
                          ),
                        ],
                        footnote: 'inventory.avg_cost_hint'.tr(),
                      ),
                      _Section(
                        title: 'inventory.values'.tr(),
                        rows: [
                          (
                            'inventory.stock_value'.tr(),
                            AppFormat.money(row.stockValue),
                            null,
                          ),
                          (
                            'inventory.sold_cost'.tr(),
                            AppFormat.money(row.soldCost),
                            null,
                          ),
                          (
                            'inventory.sales_value'.tr(),
                            AppFormat.money(row.salesValue),
                            null,
                          ),
                          (
                            'inventory.profit'.tr(),
                            AppFormat.money(row.totalProfit),
                            row.totalProfit < 0
                                ? AppColors.error
                                : AppColors.success,
                          ),
                        ],
                        footnote: 'inventory.sales_value_hint'.tr(),
                      ),
                      if (notes.isNotEmpty) _Notes(notes: notes),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RepNote extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.infoLight,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Text(
        'inventory.rep_note'.tr(),
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: AppTextTheme.caption.copyWith(color: AppColors.info),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.rows, this.footnote});

  final String title;

  /// (العنوان، القيمة، لون القيمة).
  final List<(String, String, Color?)> rows;
  final String? footnote;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8.h,
        children: [
          Text(
            title,
            style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.w700),
          ),
          for (final (label, value, color) in rows)
            Row(
              children: [
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.caption,
                  ),
                ),
                SizedBox(width: 8.w),
                Text(
                  value,
                  maxLines: 1,
                  style: AppTextTheme.body2.copyWith(
                    fontWeight: FontWeight.w600,
                    color: color ?? AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          if (footnote != null)
            Text(
              footnote!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.caption.copyWith(
                fontSize: 10.sp,
                color: AppColors.textHint,
              ),
            ),
        ],
      ),
    );
  }
}

class _Notes extends StatelessWidget {
  const _Notes({required this.notes});

  final List<String> notes;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6.h,
        children: [
          Text(
            'inventory.notes'.tr(),
            style: AppTextTheme.body2.copyWith(fontWeight: FontWeight.w700),
          ),
          for (final note in notes)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.notes_rounded,
                  size: 14.sp,
                  color: AppColors.textHint,
                ),
                SizedBox(width: 6.w),
                Expanded(child: Text(note, style: AppTextTheme.caption)),
              ],
            ),
        ],
      ),
    );
  }
}
