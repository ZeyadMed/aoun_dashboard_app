// `easy_localization` بتصدّر `TextDirection` بتاعة intl، وإحنا عايزين
// بتاعة Flutter، فبنخفيها من هنا.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../shared/contract_badges.dart';
import '../../data/client_orders_model_request.dart';

/// كارت طلب العميل: العميل والتليفون، التاريخ، الإجمالي، طريقة الدفع،
/// وعدد الأصناف.
class ClientOrderCard extends StatelessWidget {
  const ClientOrderCard({super.key, required this.order, required this.onTap});

  final ClientOrder order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.bgSecondary,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.clientName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextTheme.h4,
                        ),
                        if (order.clientPhone.isNotEmpty)
                          Text(
                            order.clientPhone,
                            maxLines: 1,
                            textDirection: TextDirection.ltr,
                            style: AppTextTheme.caption,
                          ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  ClientOrderStatusChip(status: order.status),
                ],
              ),
              SizedBox(height: 10.h),
              Row(
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        AppFormat.money(order.totalAmount),
                        style: AppTextTheme.body1.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.mainAppColor,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  OrderPaymentMethodChip(method: order.paymentMethod),
                ],
              ),
              SizedBox(height: 8.h),
              Row(
                children: [
                  Icon(
                    Icons.event_outlined,
                    size: 13.sp,
                    color: AppColors.textHint,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    AppFormat.date(order.orderDate),
                    style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                  ),
                  SizedBox(width: 12.w),
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 13.sp,
                    color: AppColors.textHint,
                  ),
                  SizedBox(width: 4.w),
                  Expanded(
                    child: Text(
                      'client_orders.items_count'.plural(order.items.length),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
