import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../models/treasury_model.dart';
import '../../../../shared/treasury_widgets.dart';
import '../logic/treasury_details_bloc.dart';

/// هيدر مضغوط (عشان التبويبات تاخد أكبر مساحة على الموبايل الصغير): الاسم
/// والمندوب على جنب والرصيد على الجنب التاني، وتحتهم النوع ومشتركة ومتوقفة.
class TreasuryDetailsHeader extends StatelessWidget {
  const TreasuryDetailsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final treasury = context.select<TreasuryDetailsBloc, Treasury?>(
      (b) => b.state.data,
    );
    if (treasury == null) return const SizedBox.shrink();
    final representative = treasury.representativeName;
    final horizontal = context.contentHorizontalPadding(16.w);

    return Container(
      margin: EdgeInsetsDirectional.fromSTEB(horizontal, 8.h, horizontal, 8.h),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      treasury.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.h4,
                    ),
                    if (representative != null &&
                        representative.isNotEmpty) ...[
                      SizedBox(height: 4.h),
                      TreasuryInfoLine(
                        icon: Icons.badge_outlined,
                        text: representative,
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'treasuries.balance'.tr(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.caption,
                    ),
                    SizedBox(height: 2.h),
                    SignedMoneyText(
                      treasury.currentBalance,
                      style: AppTextTheme.h3,
                      alignment: AlignmentDirectional.centerEnd,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Wrap(
            spacing: 6.w,
            runSpacing: 6.h,
            children: [
              TreasuryTypeChip(type: treasury.type),
              if (treasury.sharedWithAllRepresentatives)
                AppChip(
                  label: 'treasury_common.shared'.tr(),
                  icon: Icons.groups_outlined,
                  color: AppColors.info,
                  background: AppColors.infoLight,
                ),
              if (!treasury.isActive) const TreasuryInactiveChip(),
            ],
          ),
        ],
      ),
    );
  }
}
