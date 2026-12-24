import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/contract_details_model.dart';

/// ملخص السداد: دايرة التقدّم وعدد الأقساط المدفوعة، والمبالغ.
class ContractSummaryCard extends StatelessWidget {
  const ContractSummaryCard({super.key, required this.summary});

  final ContractDetailsSummary summary;

  @override
  Widget build(BuildContext context) {
    final horizontal = context.contentHorizontalPadding(16.w);

    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(horizontal, 14.h, horizontal, 0),
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: AppColors.bgSecondary,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            _ProgressRing(summary: summary),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                spacing: 6.h,
                children: [
                  _AmountRow(
                    label: 'contracts.total'.tr(),
                    value: summary.totalContractAmount,
                    color: AppColors.textPrimary,
                  ),
                  _AmountRow(
                    label: 'contracts.paid'.tr(),
                    value: summary.totalPaid,
                    color: AppColors.success,
                  ),
                  _AmountRow(
                    label: 'contracts.remaining'.tr(),
                    value: summary.totalRemaining,
                    color: AppColors.warning,
                  ),
                  if (summary.overdueAmount > 0)
                    _AmountRow(
                      label: 'contracts.overdue'.tr(),
                      value: summary.overdueAmount,
                      color: AppColors.error,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing({required this.summary});

  final ContractDetailsSummary summary;

  @override
  Widget build(BuildContext context) {
    final size = 76.r;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: summary.progress,
                strokeWidth: 7.r,
                strokeCap: StrokeCap.round,
                backgroundColor: AppColors.bgTertiary,
                valueColor: const AlwaysStoppedAnimation(AppColors.success),
              ),
              Center(
                child: Padding(
                  padding: EdgeInsets.all(10.r),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      AppFormat.percent(summary.progressPercent),
                      style: AppTextTheme.body2.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (summary.totalInstallmentsCount > 0) ...[
          SizedBox(height: 6.h),
          Text(
            'contracts.installments_progress'.tr(
              namedArgs: {
                'paid': '${summary.paidInstallmentsCount}',
                'total': '${summary.totalInstallmentsCount}',
              },
            ),
            maxLines: 1,
            style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
          ),
        ],
      ],
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final num value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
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
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerEnd,
            child: Text(
              AppFormat.money(value),
              style: AppTextTheme.body2.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
