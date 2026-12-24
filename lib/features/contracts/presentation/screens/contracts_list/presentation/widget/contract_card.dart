import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/enum/app_enums.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../data/contracts_list_model_request.dart';

/// كارت العقد في ليستة المبيعات.
class ContractCard extends StatelessWidget {
  const ContractCard({super.key, required this.contract, required this.onTap});

  final ContractListItem contract;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // العقد الملغي بيبهت شوية عشان يبان إنه مش ساري.
    final cancelled = contract.status == ContractStatus.cancelled;

    return Opacity(
      opacity: cancelled ? 0.65 : 1,
      child: Material(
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
                _Header(contract: contract),
                if (contract.productNames != null) ...[
                  SizedBox(height: 8.h),
                  _IconText(
                    icon: Icons.inventory_2_outlined,
                    text: contract.productNames!,
                  ),
                ],
                SizedBox(height: 10.h),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4.r),
                  child: LinearProgressIndicator(
                    value: contract.paidRatio,
                    minHeight: 6.h,
                    backgroundColor: AppColors.bgTertiary,
                    valueColor: const AlwaysStoppedAnimation(AppColors.success),
                  ),
                ),
                SizedBox(height: 8.h),
                _Amounts(contract: contract),
                SizedBox(height: 8.h),
                _Meta(contract: contract),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// رقم العقد واسم العميل، والـ chips.
class _Header extends StatelessWidget {
  const _Header({required this.contract});

  final ContractListItem contract;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'contracts.contract_no'
                    .tr(namedArgs: {'id': '${contract.id}'}),
                maxLines: 1,
                style: AppTextTheme.caption.copyWith(
                  color: AppColors.mainAppColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                contract.clientName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.h4,
              ),
              SizedBox(height: 6.h),
              Wrap(
                spacing: 6.w,
                runSpacing: 4.h,
                children: [
                  PaymentTypeChip(type: contract.paymentType),
                  if (contract.isDirectContract) const DirectContractChip(),
                ],
              ),
            ],
          ),
        ),
        SizedBox(width: 8.w),
        ContractStatusChip(status: contract.status),
      ],
    );
  }
}

/// الإجمالي والمدفوع والباقي.
class _Amounts extends StatelessWidget {
  const _Amounts({required this.contract});

  final ContractListItem contract;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _Amount(
            label: 'contracts.total'.tr(),
            value: contract.totalContractAmount,
            color: AppColors.textPrimary,
          ),
        ),
        Expanded(
          child: _Amount(
            label: 'contracts.paid'.tr(),
            value: contract.totalPaid,
            color: AppColors.success,
            alignment: CrossAxisAlignment.center,
          ),
        ),
        Expanded(
          child: _Amount(
            label: 'contracts.remaining'.tr(),
            value: contract.remainingAmount,
            color: AppColors.warning,
            alignment: CrossAxisAlignment.end,
          ),
        ),
      ],
    );
  }
}

class _Amount extends StatelessWidget {
  const _Amount({
    required this.label,
    required this.value,
    required this.color,
    this.alignment = CrossAxisAlignment.start,
  });

  final String label;
  final num value;
  final Color color;
  final CrossAxisAlignment alignment;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(
          label,
          maxLines: 1,
          style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
        ),
        // `FittedBox` عشان المبالغ الكبيرة متتقصّش على الشاشات الصغيرة.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            AppFormat.money(value),
            style: AppTextTheme.body2.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

/// تاريخ البيع والمندوب.
class _Meta extends StatelessWidget {
  const _Meta({required this.contract});

  final ContractListItem contract;

  @override
  Widget build(BuildContext context) {
    final representative = contract.isManagement
        ? 'contracts.management'.tr()
        : (contract.representativeName ?? 'contracts.management'.tr());

    return Row(
      children: [
        if (contract.dateOfSale != null) ...[
          _IconText(
            icon: Icons.event_outlined,
            text: AppFormat.date(contract.dateOfSale),
            expand: false,
          ),
          SizedBox(width: 12.w),
        ],
        Expanded(
          child: _IconText(icon: Icons.person_outline, text: representative),
        ),
      ],
    );
  }
}

class _IconText extends StatelessWidget {
  const _IconText({
    required this.icon,
    required this.text,
    this.expand = true,
  });

  final IconData icon;
  final String text;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final label = Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
    );

    return Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      children: [
        Icon(icon, size: 13.sp, color: AppColors.textHint),
        SizedBox(width: 4.w),
        if (expand) Expanded(child: label) else label,
      ],
    );
  }
}
