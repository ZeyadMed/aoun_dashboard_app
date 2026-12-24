import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/enum/status.dart';
import '../../../../core/helpers/helpers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_theme.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../contracts/models/lookup_models.dart';
import '../../../contracts/presentation/shared/logic/contract_lookups_bloc.dart';
import 'representative_badges.dart';

/// اختيار الخزنة اللي هيتخصم منها المبلغ، وجنب كل خزنة رصيدها.
///
/// لو الرصيد هيبقى سالب بعد الخصم بيظهر تحذير برتقالي — السيرفر مسموح له
/// بكده، فده تنبيه مش منع.
class CommissionTreasuryField extends StatelessWidget {
  const CommissionTreasuryField({
    super.key,
    required this.selectedId,
    required this.amount,
    required this.onChanged,
    this.refundTreasuryId,
    this.refundAmount = 0,
    this.label = 'representatives.payout_treasury',
    this.validator,
  });

  /// مفتاح ترجمة العنوان.
  final String label;

  /// بدل "مطلوب" الافتراضي (الخزنة مطلوبة بشرط مثلاً).
  final String? Function(int? id)? validator;

  final int? selectedId;

  /// المبلغ اللي هيتخصم.
  final num amount;
  final ValueChanged<int?> onChanged;

  /// في تعديل سند: المبلغ القديم بيرجع لخزنته الأول قبل الخصم الجديد.
  final int? refundTreasuryId;
  final num refundAmount;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ContractLookupsBloc, ContractLookupsState>(
      builder: (context, state) {
        final treasuries = state.data?.treasuries ?? const <TreasuryLookup>[];
        final failed = context
            .read<ContractLookupsBloc>()
            .failedTypes
            .contains(LookupType.treasuries);

        TreasuryLookup? selected;
        for (final t in treasuries) {
          if (t.id == selectedId) selected = t;
        }

        final balance = selected?.balance;
        final after = balance == null
            ? null
            : balance +
                (selected!.id == refundTreasuryId ? refundAmount : 0) -
                amount;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppFieldLabel(
              label: label.tr(),
              required: true,
            ),
            SizedBox(height: 6.h),
            DropdownButtonFormField<int>(
              // بيتبني من جديد لما القايمة توصل عشان القيمة المختارة تظهر.
              key: ValueKey('treasury-${treasuries.length}'),
              initialValue: selected?.id,
              isExpanded: true,
              validator: validator ??
                  (id) => id == null ? 'common.required_field'.tr() : null,
              onChanged: onChanged,
              hint: Text(
                state.status == Status.loading
                    ? 'common.loading'.tr()
                    : 'contracts.choose'.tr(),
                style: AppTextTheme.caption,
              ),
              decoration: InputDecoration(
                prefixIcon: Icon(
                  Icons.account_balance_outlined,
                  size: 18.sp,
                  color: AppColors.textHint,
                ),
                filled: true,
                fillColor: AppColors.bgSecondary,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.r),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
              items: [
                for (final t in treasuries)
                  DropdownMenuItem(
                    value: t.id,
                    child: _TreasuryOption(treasury: t),
                  ),
              ],
            ),
            if (failed) ...[
              SizedBox(height: 4.h),
              TextButton.icon(
                onPressed: () => context.read<ContractLookupsBloc>().add(
                      const LoadContractLookupsEvent(
                        {LookupType.treasuries},
                        refresh: true,
                      ),
                    ),
                icon: Icon(Icons.refresh, size: 16.sp),
                label: Text(
                  'common.retry'.tr(),
                  style: AppTextTheme.caption,
                ),
              ),
            ],
            if (after != null && after < 0 && amount > 0) ...[
              SizedBox(height: 6.h),
              _NegativeWarning(after: after),
            ],
          ],
        );
      },
    );
  }
}

class _TreasuryOption extends StatelessWidget {
  const _TreasuryOption({required this.treasury});

  final TreasuryLookup treasury;

  @override
  Widget build(BuildContext context) {
    final balance = treasury.balance;
    return Row(
      children: [
        Expanded(
          child: Text(
            treasury.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.body2,
          ),
        ),
        if (balance != null) ...[
          SizedBox(width: 8.w),
          Text(
            AppFormat.money(balance),
            style: AppTextTheme.caption.copyWith(
              color: signedColor(balance, positive: AppColors.textSecondary),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }
}

class _NegativeWarning extends StatelessWidget {
  const _NegativeWarning({required this.after});

  final num after;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.warningLight,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            size: 16.sp,
            color: AppColors.warning,
          ),
          SizedBox(width: 6.w),
          Expanded(
            child: Text(
              'representatives.negative_balance_warning'.tr(
                namedArgs: {'amount': AppFormat.money(after)},
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.caption.copyWith(
                color: AppColors.warning,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
