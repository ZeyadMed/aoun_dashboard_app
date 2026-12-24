import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../data/client_orders_model_request.dart';
import '../logic/client_order_actions_bloc.dart';
import 'client_order_details_sheet.dart';
import 'convert_order_sheet.dart';

/// تسلسل الأكشنز من كارت الطلب: التفاصيل ← التحويل أو الرفض ← النتيجة.
///
/// كل خطوة بتستنى اللي قبلها تتقفل الأول، عشان مفيش sheet أو dialog
/// يتفتح فوق التاني.
abstract final class ClientOrderActions {
  const ClientOrderActions._();

  static Future<void> openDetails(
    BuildContext context,
    ClientOrder order,
  ) async {
    final action = await ClientOrderDetailsSheet.show(context, order: order);
    if (action == null || !context.mounted) return;

    switch (action) {
      case ClientOrderSheetAction.convert:
        final contractIds = await ConvertOrderSheet.show(context, order: order);
        if (contractIds != null && context.mounted) {
          await _showResult(context, contractIds);
        }

      case ClientOrderSheetAction.reject:
        final confirmed = await _confirmReject(context, order);
        if (confirmed && context.mounted) {
          context
              .read<ClientOrderActionsBloc>()
              .add(RejectClientOrderEvent(order.id));
        }
    }
  }

  static Future<bool> _confirmReject(
    BuildContext context,
    ClientOrder order,
  ) =>
      AppConfirmDialog.show(
        context,
        title: 'client_orders.reject_title'.tr(),
        message: 'client_orders.reject_body'
            .tr(namedArgs: {'name': order.clientName}),
        confirmLabel: 'client_orders.reject'.tr(),
      );

  /// "تم إنشاء {n} عقد" ولينك لكل عقد.
  static Future<void> _showResult(
    BuildContext context,
    List<int> contractIds,
  ) async {
    final contractId = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        icon: Icon(
          Icons.check_circle_outline,
          size: 44.sp,
          color: AppColors.success,
        ),
        title: Text(
          contractIds.isEmpty
              ? 'client_orders.converted'.tr()
              : 'client_orders.contracts_created'
                  .tr(namedArgs: {'n': '${contractIds.length}'}),
          textAlign: TextAlign.center,
          style: AppTextTheme.h4,
        ),
        content: contractIds.isEmpty
            ? null
            : SingleChildScrollView(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: [
                    for (final id in contractIds)
                      ActionChip(
                        avatar: Icon(
                          Icons.receipt_long_outlined,
                          size: 16.sp,
                          color: AppColors.mainAppColor,
                        ),
                        label: Text(
                          'contracts.contract_no'
                              .tr(namedArgs: {'id': '$id'}),
                          style: AppTextTheme.caption.copyWith(
                            color: AppColors.mainAppColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        onPressed: () => Navigator.of(dialogContext).pop(id),
                      ),
                  ],
                ),
              ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text('common.close'.tr(), style: AppTextTheme.body2),
          ),
        ],
      ),
    );

    if (contractId != null && context.mounted) {
      await context.push(AppRouter.contractDetailsPath(contractId));
    }
  }
}
