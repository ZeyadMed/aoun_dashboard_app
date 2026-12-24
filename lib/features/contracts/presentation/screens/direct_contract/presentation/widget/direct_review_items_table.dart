import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../data/direct_contract_model_request.dart';

/// جدول الأصناف في المراجعة: الصنف | الكمية | سعر التكلفة | الإجمالي.
class DirectReviewItemsTable extends StatelessWidget {
  const DirectReviewItemsTable({super.key, required this.items});

  final List<DirectContractItem> items;

  @override
  Widget build(BuildContext context) {
    final header = AppTextTheme.caption.copyWith(
      fontSize: 11.sp,
      color: AppColors.textHint,
      fontWeight: FontWeight.w700,
    );
    final cell = AppTextTheme.caption.copyWith(
      fontSize: 12.sp,
      color: AppColors.textPrimary,
    );

    Widget text(String value, TextStyle style, {bool ltr = false}) => Padding(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
      child: Text(
        value,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        textDirection: ltr ? TextDirection.ltr : null,
        textAlign: TextAlign.start,
        style: style,
      ),
    );

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Table(
        columnWidths: const {
          0: FlexColumnWidth(2.2),
          1: FlexColumnWidth(),
          2: FlexColumnWidth(1.4),
          3: FlexColumnWidth(1.4),
        },
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        border: TableBorder(
          horizontalInside: BorderSide(color: AppColors.border),
        ),
        children: [
          TableRow(
            decoration: BoxDecoration(color: AppColors.bgTertiary),
            children: [
              text('direct_contract.table.item'.tr(), header),
              text('direct_contract.table.quantity'.tr(), header),
              text('direct_contract.table.cost'.tr(), header),
              text('direct_contract.table.total'.tr(), header),
            ],
          ),
          for (final item in items)
            TableRow(
              children: [
                text(
                  item.productName.trim().isEmpty ? '—' : item.productName,
                  cell.copyWith(fontWeight: FontWeight.w600),
                ),
                text(AppFormat.quantity(item.quantity), cell, ltr: true),
                text(AppFormat.number(item.purchasePrice), cell, ltr: true),
                text(AppFormat.number(item.total), cell, ltr: true),
              ],
            ),
        ],
      ),
    );
  }
}
