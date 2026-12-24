import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../data/contracts_list_model_request.dart';

/// الفلاتر المختارة كـ Chips فوق الليستة — كل Chip بتتشال لوحدها.
class ContractsActiveFilters extends StatelessWidget {
  const ContractsActiveFilters({
    super.key,
    required this.filter,
    required this.onChanged,
  });

  final ContractsFilter filter;
  final ValueChanged<ContractsFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    final chips = <(String, ContractsFilter Function())>[
      if (filter.paymentType != null)
        (filter.paymentType!.label, filter.withoutPaymentType),
      if (filter.isDirect != null)
        (
          (filter.isDirect! ? 'contracts.direct' : 'contracts.from_warehouse')
              .tr(),
          filter.withoutSource,
        ),
      if (filter.status != null) (filter.status!.label, filter.withoutStatus),
      if (filter.representativeId != null)
        (
          filter.representativeName ?? 'contracts.management'.tr(),
          filter.withoutRepresentative,
        ),
      if (filter.hasDateRange)
        (
          '${AppFormat.date(filter.fromDate)} - ${AppFormat.date(filter.toDate)}',
          filter.withoutDateRange,
        ),
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (label, remove) in chips) ...[
            _RemovableChip(label: label, onRemove: () => onChanged(remove())),
            SizedBox(width: 6.w),
          ],
          if (chips.length > 1)
            TextButton(
              onPressed: () => onChanged(const ContractsFilter()),
              child: Text(
                'contracts.clear_filters'.tr(),
                style: AppTextTheme.caption.copyWith(color: AppColors.error),
              ),
            ),
        ],
      ),
    );
  }
}

class _RemovableChip extends StatelessWidget {
  const _RemovableChip({required this.label, required this.onRemove});

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(10.w, 4.h, 4.w, 4.h),
      decoration: BoxDecoration(
        color: AppColors.mainLight,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.mainAppColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 180.w),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextTheme.caption.copyWith(
                color: AppColors.mainAppColor,
                fontWeight: FontWeight.w600,
                fontSize: 12.sp,
              ),
            ),
          ),
          SizedBox(width: 2.w),
          InkResponse(
            onTap: onRemove,
            radius: 14.r,
            child: Padding(
              padding: EdgeInsets.all(2.r),
              child: Icon(
                Icons.close,
                size: 14.sp,
                color: AppColors.mainAppColor,
                semanticLabel: 'common.delete'.tr(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
