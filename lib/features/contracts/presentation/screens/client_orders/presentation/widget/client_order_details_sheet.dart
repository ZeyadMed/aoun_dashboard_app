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
import '../../../../shared/contract_badges.dart';
import '../../data/client_orders_model_request.dart';

/// الأكشن اللي المستخدم اختاره من تفاصيل الطلب.
enum ClientOrderSheetAction { convert, reject }

/// تفاصيل الطلب: الأصناف وطريقة دفع كل صنف، العنوان، الميعاد،
/// والملاحظات. للطلب "قيد الانتظار" فيه زرار "تحويل لعقد" و"رفض".
abstract final class ClientOrderDetailsSheet {
  const ClientOrderDetailsSheet._();

  static Future<ClientOrderSheetAction?> show(
    BuildContext context, {
    required ClientOrder order,
  }) {
    return showModalBottomSheet<ClientOrderSheetAction>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.bgPrimary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      builder: (_) => _DetailsView(order: order),
    );
  }
}

class _DetailsView extends StatelessWidget {
  const _DetailsView({required this.order});

  final ClientOrder order;

  @override
  Widget build(BuildContext context) {
    final canAct =
        order.isPending && getIt<PermissionsService>().canManageContracts;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: context.screenHeight * 0.85),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppSheetHeader(
            titleWidget: _Title(order: order),
            trailing: ClientOrderStatusChip(status: order.status),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 16.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final item in order.items) ...[
                    _ItemTile(item: item),
                    SizedBox(height: 8.h),
                  ],
                  SizedBox(height: 4.h),
                  AppInfoCard(rows: _infoRows()),
                ],
              ),
            ),
          ),
          if (canAct)
            SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context)
                            .pop(ClientOrderSheetAction.reject),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: const BorderSide(color: AppColors.error),
                          minimumSize: Size(0, 50.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14.r),
                          ),
                        ),
                        child: Text(
                          'client_orders.reject'.tr(),
                          style: AppTextTheme.body2.copyWith(
                            color: AppColors.error,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      flex: 2,
                      child: AppSubmitButton(
                        label: 'client_orders.convert'.tr(),
                        icon: Icons.receipt_long_outlined,
                        onPressed: () => Navigator.of(context)
                            .pop(ClientOrderSheetAction.convert),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<AppInfoRowData> _infoRows() => [
        AppInfoRowData(
          Icons.payments_outlined,
          'client_orders.total'.tr(),
          AppFormat.money(order.totalAmount),
        ),
        if (order.downPayment > 0)
          AppInfoRowData(
            Icons.savings_outlined,
            'contracts.down_payment'.tr(),
            AppFormat.money(order.downPayment),
          ),
        if (order.installmentsCount > 0)
          AppInfoRowData(
            Icons.calendar_month_outlined,
            'client_orders.installments'.tr(),
            '${order.installmentsCount} × '
                '${AppFormat.money(order.installmentAmount)}',
          ),
        AppInfoRowData(
          Icons.phone_outlined,
          'contracts.phone'.tr(),
          order.clientPhone,
          isLtr: true,
        ),
        if (order.deliveryAddress != null)
          AppInfoRowData(
            Icons.location_on_outlined,
            'client_orders.delivery_address'.tr(),
            order.deliveryAddress!,
          ),
        if (order.preferredDeliveryDate != null)
          AppInfoRowData(
            Icons.local_shipping_outlined,
            'client_orders.preferred_date'.tr(),
            AppFormat.date(order.preferredDeliveryDate),
          ),
        if (order.notes != null)
          AppInfoRowData(Icons.notes, 'contracts.notes'.tr(), order.notes!),
      ];
}

class _Title extends StatelessWidget {
  const _Title({required this.order});

  final ClientOrder order;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'client_orders.order_no'.tr(namedArgs: {'id': '${order.id}'}),
          maxLines: 1,
          style: AppTextTheme.caption.copyWith(
            color: AppColors.mainAppColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          order.clientName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextTheme.h4,
        ),
        Text(AppFormat.date(order.orderDate), style: AppTextTheme.caption),
      ],
    );
  }
}

/// صنف في الطلب وطريقة دفعه — والتقسيط بيعرض المدة والمقدم والقسط.
class _ItemTile extends StatelessWidget {
  const _ItemTile({required this.item});

  final ClientOrderItem item;

  @override
  Widget build(BuildContext context) {
    final installmentInfo = [
      if (item.installmentMonths != null && item.installmentMonths! > 0)
        'client_orders.months'
            .tr(namedArgs: {'n': '${item.installmentMonths}'}),
      if (item.downPayment != null && item.downPayment! > 0)
        'client_orders.down'
            .tr(namedArgs: {'amount': AppFormat.money(item.downPayment)}),
      if (item.monthlyInstallment != null && item.monthlyInstallment! > 0)
        'client_orders.monthly'.tr(
          namedArgs: {'amount': AppFormat.money(item.monthlyInstallment)},
        ),
    ].join(' · ');

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  item.productName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.body2.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              OrderPaymentMethodChip(method: item.paymentMethod),
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            '${AppFormat.number(item.quantity)} × ${AppFormat.money(item.price)}'
            ' = ${AppFormat.money(item.lineTotal)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption,
          ),
          if (item.isInstallment && installmentInfo.isNotEmpty) ...[
            SizedBox(height: 4.h),
            Text(
              installmentInfo,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.caption.copyWith(
                color: AppColors.mainAppColor,
                fontSize: 11.sp,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
