import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../clients/presentation/shared/client_avatar.dart';
import '../../../../../../clients/presentation/shared/client_contact_actions.dart';
import '../../../../../models/supplier_model.dart';
import 'supplier_card_menu.dart';

/// كارت مورد: الاسم والموبايل (اتصال وواتساب)، وأكتر صنف، والمتبقي بخط
/// كبير ("مسدد" بالأخضر لو صفر)، وآخر توريد، ونسبة المدفوع.
class SupplierCard extends StatelessWidget {
  const SupplierCard({super.key, required this.item, required this.onTap});

  final SupplierListItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final supplier = item.supplier;
    final goods = item.goods;

    return Material(
      color: AppColors.bgSecondary,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          padding: EdgeInsetsDirectional.fromSTEB(14.w, 12.h, 4.w, 12.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ClientAvatar(name: supplier.fullName, size: 44),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          supplier.fullName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextTheme.body1.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          AppFormat.phone(supplier.phoneNumber),
                          maxLines: 1,
                          textDirection: TextDirection.ltr,
                          style: AppTextTheme.caption,
                        ),
                      ],
                    ),
                  ),
                  ClientContactActions(
                    phoneNumber: supplier.phoneNumber,
                    size: 32,
                    onUnavailable: () =>
                        AppSnack.error(context, 'common.app_not_installed'.tr()),
                  ),
                  SupplierCardMenu(supplier: supplier),
                ],
              ),
              Padding(
                padding: EdgeInsetsDirectional.only(end: 10.w, top: 10.h),
                child: _Numbers(item: item, goods: goods),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Numbers extends StatelessWidget {
  const _Numbers({required this.item, required this.goods});

  final SupplierListItem item;
  final String? goods;

  @override
  Widget build(BuildContext context) {
    final settled = item.remainingAmount <= 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (goods != null)
                    AppChip(
                      label: goods!,
                      icon: Icons.inventory_2_outlined,
                      color: AppColors.mainAppColor,
                      background: AppColors.mainLight,
                    ),
                  SizedBox(height: 6.h),
                  Text(
                    'suppliers.last_supply'.tr(
                      namedArgs: {'date': AppFormat.date(item.lastSupplyDate)},
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextTheme.caption,
                  ),
                ],
              ),
            ),
            SizedBox(width: 8.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'suppliers.remaining'.tr(),
                  style: AppTextTheme.caption,
                ),
                Text(
                  settled ? 'suppliers.settled'.tr() : AppFormat.money(item.remainingAmount),
                  maxLines: 1,
                  style: AppTextTheme.h4.copyWith(
                    color: settled ? AppColors.success : AppColors.error,
                  ),
                ),
              ],
            ),
          ],
        ),
        SizedBox(height: 10.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(4.r),
          child: LinearProgressIndicator(
            value: item.paidRatio,
            minHeight: 6.h,
            backgroundColor: AppColors.bgTertiary,
            color: AppColors.success,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          'suppliers.paid_of_total'.tr(
            namedArgs: {
              'paid': AppFormat.money(item.paidAmount),
              'total': AppFormat.money(item.totalAmount),
            },
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
        ),
      ],
    );
  }
}
