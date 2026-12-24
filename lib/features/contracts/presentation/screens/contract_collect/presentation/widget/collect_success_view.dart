import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../data/contract_collect_model_request.dart';
import 'collect_receipt_actions.dart';

/// "تم التحصيل ✓": المبلغ، رقم السند، والأقساط اللي اتغطت، وأزرار
/// الإيصال. تفاصيل العقد بتتحدّث لوحدها في الخلفية.
class CollectSuccessView extends StatelessWidget {
  const CollectSuccessView({super.key, required this.receipt});

  final PaymentReceipt receipt;

  @override
  Widget build(BuildContext context) {
    final horizontal = context.contentHorizontalPadding(16.w);
    final draft = receipt.draft;

    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: horizontal, vertical: 24.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 80.r,
              height: 80.r,
              decoration: const BoxDecoration(
                color: AppColors.successLight,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_rounded,
                size: 44.sp,
                color: AppColors.success,
              ),
            ),
          ),
          SizedBox(height: 14.h),
          Text(
            (draft.isEdit
                    ? 'installments.success_edit_title'
                    : 'installments.success_title')
                .tr(),
            textAlign: TextAlign.center,
            style: AppTextTheme.h3,
          ),
          SizedBox(height: 6.h),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              AppFormat.money(receipt.amount),
              style: AppTextTheme.h2.copyWith(color: AppColors.success),
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            '${draft.client.fullName} · ${'contracts.contract_no'.tr(
              namedArgs: {'id': '${receipt.contractId}'},
            )}',
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption,
          ),
          SizedBox(height: 20.h),
          AppInfoCard(
            rows: [
              AppInfoRowData(
                Icons.tag,
                'installments.voucher'.tr(),
                receipt.voucherNumber.isEmpty ? '-' : receipt.voucherNumber,
                isLtr: true,
              ),
              AppInfoRowData(
                Icons.event_outlined,
                'installments.receipt.date'.tr(),
                AppFormat.dateTime(receipt.date),
                isLtr: true,
              ),
              if (draft.treasuryName != null)
                AppInfoRowData(
                  Icons.account_balance_outlined,
                  'contracts.treasury'.tr(),
                  draft.treasuryName!,
                ),
              AppInfoRowData(
                Icons.account_balance_wallet_outlined,
                'installments.remaining_after'.tr(),
                AppFormat.money(draft.remainingAfter),
                valueColor: AppColors.warning,
              ),
            ],
          ),
          if (receipt.allocations.isNotEmpty) ...[
            SizedBox(height: 16.h),
            _Covered(receipt: receipt),
          ],
          SizedBox(height: 24.h),
          CollectReceiptActions(receipt: receipt),
          SizedBox(height: 8.h),
          TextButton(
            onPressed: () => context.pop(),
            child: Text(
              'installments.done'.tr(),
              style: AppTextTheme.body2.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// الأقساط اللي الدفعة غطّتها: "قسط 4 · 1,000 ج.م".
class _Covered extends StatelessWidget {
  const _Covered({required this.receipt});

  final PaymentReceipt receipt;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppFieldLabel(label: 'installments.covered_title'.tr()),
        SizedBox(height: 8.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: [
            for (final allocation in receipt.allocations)
              AppChip(
                icon: Icons.check_circle_outline,
                label: '${'installments.covered_line'.tr(
                  namedArgs: {'n': '${allocation.sequence}'},
                )} · ${AppFormat.money(allocation.amount)}',
                color: AppColors.success,
                background: AppColors.successLight,
              ),
          ],
        ),
      ],
    );
  }
}
