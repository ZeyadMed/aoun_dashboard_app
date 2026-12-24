import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../models/shareholder_model.dart';
import '../../../../shared/capital_movement_sheet.dart';
import '../../../../shared/capitalize_profit_sheet.dart';
import '../logic/shareholder_details_bloc.dart';

/// زرارين ثابتين تحت: "إيداع / سحب"، و"رسملة ربح" (disabled لو الربح
/// المعلّق ≤ 0).
class ShareholderDetailsActions extends StatelessWidget {
  const ShareholderDetailsActions({super.key});

  @override
  Widget build(BuildContext context) {
    if (!getIt<PermissionsService>().canEditShareholders) {
      return const SizedBox.shrink();
    }
    final s = context.select<ShareholderDetailsBloc, Shareholder?>(
      (bloc) => bloc.state.data,
    );
    if (s == null) return const SizedBox.shrink();

    final horizontal = context.contentHorizontalPadding(16.w);
    return SafeArea(
      top: false,
      child: Container(
        padding: EdgeInsetsDirectional.fromSTEB(
          horizontal,
          10.h,
          horizontal,
          10.h,
        ),
        decoration: const BoxDecoration(
          color: AppColors.bgSecondary,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => CapitalMovementSheet.showForShareholder(
                  context,
                  shareholder: s,
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: Size(0, 46.h),
                  side: const BorderSide(color: AppColors.mainAppColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                icon: Icon(Icons.swap_vert_rounded, size: 20.sp),
                label: Text(
                  'shareholders.deposit_withdraw'.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.body2.copyWith(
                    color: AppColors.mainAppColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: FilledButton.icon(
                onPressed: s.canCapitalize
                    ? () => CapitalizeProfitSheet.show(context, shareholder: s)
                    : null,
                style: FilledButton.styleFrom(
                  minimumSize: Size(0, 46.h),
                  backgroundColor: AppColors.violet,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                icon: Icon(Icons.star_rounded, size: 20.sp),
                label: Text(
                  'shareholders.capitalize_action'.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.buttonSmall,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
