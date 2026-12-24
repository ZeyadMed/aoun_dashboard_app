import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/contract_details_model.dart';
import '../logic/contract_actions_bloc.dart';
import 'contract_confirm_dialogs.dart';
import 'contract_tab_empty.dart';

/// تبويب "الدفعات": سندات القبض على العقد (المقدم وتحصيل الأقساط).
///
/// دفعة التحصيل بتتعدّل لو `canEdit` وبتتحذف لو `canDelete` (بيرجعوا من
/// السيرفر)، والاتنين محتاجين `Clients.FullAccess`.
class ContractPaymentsTab extends StatelessWidget {
  const ContractPaymentsTab({super.key, required this.details});

  final ContractDetails details;

  @override
  Widget build(BuildContext context) {
    final payments = details.payments;

    if (payments.isEmpty) {
      return ContractTabEmpty(
        icon: Icons.receipt_long_outlined,
        message: 'contracts.no_payments'.tr(),
      );
    }

    final horizontal = context.contentHorizontalPadding(16.w);
    final canManage = getIt<PermissionsService>().canManageContracts;

    return SliverPadding(
      padding: EdgeInsetsDirectional.fromSTEB(horizontal, 12.h, horizontal, 0),
      sliver: SliverList.separated(
        itemCount: payments.length,
        separatorBuilder: (_, _) => SizedBox(height: 8.h),
        itemBuilder: (context, index) => _PaymentCard(
          payment: payments[index],
          details: details,
          canManage: canManage,
        ),
      ),
    );
  }
}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({
    required this.payment,
    required this.details,
    required this.canManage,
  });

  final ContractPayment payment;
  final ContractDetails details;
  final bool canManage;

  /// نفس فورم التحصيل متعبّي بالدفعة. التفاصيل بتتحدّث لوحدها بعد الحفظ.
  void _edit(BuildContext context) =>
      context.push(AppRouter.contractPaymentEditPath(details.id, payment.id));

  Future<void> _delete(BuildContext context) async {
    final bloc = context.read<ContractActionsBloc>();
    final confirmed = await DeletePaymentDialog.show(context, payment: payment);
    if (!confirmed) return;

    bloc.add(
      DeletePaymentEvent(
        details.id,
        voucherId: payment.id,
        clientId: details.client.id,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDownPayment = payment.kind == ContractPaymentKind.downPayment;
    final covered = payment.installments.map((c) => '${c.sequence}').join('، ');
    final showActions = canManage && (payment.canEdit || payment.canDelete);

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 36.r,
                height: 36.r,
                decoration: BoxDecoration(
                  color: isDownPayment
                      ? AppColors.tealLight
                      : AppColors.successLight,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isDownPayment ? Icons.savings_outlined : Icons.payments_outlined,
                  size: 18.sp,
                  color: isDownPayment ? AppColors.accentTeal : AppColors.success,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppFormat.money(payment.amount),
                      maxLines: 1,
                      style: AppTextTheme.body2.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      [
                        AppFormat.date(payment.date),
                        ?payment.treasuryName,
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              AppChip(
                label: payment.kind.label,
                color: isDownPayment ? AppColors.accentTeal : AppColors.success,
                background:
                    isDownPayment ? AppColors.tealLight : AppColors.successLight,
              ),
            ],
          ),
          if (payment.voucherNumber.isNotEmpty) ...[
            SizedBox(height: 8.h),
            _Line(
              icon: Icons.tag,
              text: 'contracts.voucher_no'
                  .tr(namedArgs: {'no': payment.voucherNumber}),
            ),
          ],
          if (covered.isNotEmpty) ...[
            SizedBox(height: 4.h),
            _Line(
              icon: Icons.checklist,
              text: 'contracts.covered_installments'
                  .tr(namedArgs: {'list': covered}),
            ),
          ],
          if (payment.notes != null) ...[
            SizedBox(height: 4.h),
            _Line(icon: Icons.notes, text: payment.notes!, maxLines: 3),
          ],
          if (showActions) ...[
            SizedBox(height: 4.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (payment.canEdit)
                  TextButton.icon(
                    onPressed: () => _edit(context),
                    icon: Icon(Icons.edit_outlined, size: 16.sp),
                    label: Text('common.edit'.tr(), style: AppTextTheme.caption),
                  ),
                if (payment.canDelete)
                  TextButton.icon(
                    onPressed: () => _delete(context),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.error,
                    ),
                    icon: Icon(Icons.delete_outline, size: 16.sp),
                    label: Text(
                      'common.delete'.tr(),
                      style: AppTextTheme.caption.copyWith(
                        color: AppColors.error,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text, this.maxLines = 1});

  final IconData icon;
  final String text;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14.sp, color: AppColors.textHint),
        SizedBox(width: 6.w),
        Expanded(
          child: Text(
            text,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
          ),
        ),
      ],
    );
  }
}
