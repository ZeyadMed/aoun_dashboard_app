import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../../core/enum/status.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/router/app_router.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../data/client_details_model_request.dart';
import '../logic/client_statement_bloc.dart';

/// كشف حساب مختصر لأحدث عقد.
///
/// لو العميل ملهوش عقود الكارت مش بيظهر خالص (السيرفر بيرد 404،
/// والـ data source بيحوّلها لحالة فاضية).
class ClientStatementCard extends StatelessWidget {
  const ClientStatementCard({super.key, required this.clientId});

  final int clientId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ClientStatementBloc, ClientStatementState>(
      builder: (context, state) {
        return switch (state.status) {
          Status.initial || Status.loading => Container(
              height: 120.h,
              decoration: BoxDecoration(
                color: AppColors.bgTertiary,
                borderRadius: BorderRadius.circular(14.r),
              ),
            ),
          Status.failure => _StatementError(
              message: state.errorMessage ?? 'common.error'.tr(),
              onRetry: () => context
                  .read<ClientStatementBloc>()
                  .add(LoadClientStatementEvent(clientId)),
            ),
          _ when state.data == null => const SizedBox.shrink(),
          _ => _StatementContent(statement: state.data!),
        };
      },
    );
  }
}

class _StatementContent extends StatelessWidget {
  const _StatementContent({required this.statement});

  final ClientStatement statement;

  @override
  Widget build(BuildContext context) {
    final title = statement.productName ??
        'clients.contract_no'.tr(namedArgs: {'id': '${statement.contractId}'});

    return Material(
      color: AppColors.mainLight,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        borderRadius: BorderRadius.circular(14.r),
        onTap: () =>
            context.push(AppRouter.contractDetailsPath(statement.contractId)),
        child: Padding(
          padding: EdgeInsets.all(14.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 18.sp,
                    color: AppColors.mainAppColor,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    'clients.statement'.tr(),
                    style: AppTextTheme.body2.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.mainAppColor,
                    ),
                  ),
                  SizedBox(width: 6.w),
                  Expanded(
                    child: Text(
                      '· $title',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.caption,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Row(
                children: [
                  _Value(
                    label: 'clients.statement_total'.tr(),
                    value: statement.totalContractAmount,
                  ),
                  _Value(
                    label: 'clients.statement_paid'.tr(),
                    value: statement.totalPaid,
                    color: AppColors.success,
                  ),
                ],
              ),
              SizedBox(height: 10.h),
              Row(
                children: [
                  _Value(
                    label: 'clients.statement_remaining'.tr(),
                    value: statement.totalRemaining,
                    color: AppColors.warning,
                  ),
                  _Value(
                    label: 'clients.statement_overdue'.tr(),
                    value: statement.overdueAmount,
                    color: statement.overdueAmount > 0
                        ? AppColors.error
                        : AppColors.textSecondary,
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

class _Value extends StatelessWidget {
  const _Value({
    required this.label,
    required this.value,
    this.color,
  });

  final String label;
  final num value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? AppColors.textPrimary;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              AppFormat.money(value),
              style: AppTextTheme.body2.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatementError extends StatelessWidget {
  const _StatementError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.errorLight,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, size: 18.sp, color: AppColors.error),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              message,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.caption.copyWith(color: AppColors.error),
            ),
          ),
          TextButton(onPressed: onRetry, child: Text('common.retry'.tr())),
        ],
      ),
    );
  }
}
