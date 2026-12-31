// `easy_localization` بتصدّر `TextDirection` بتاعة intl، وإحنا عايزين
// بتاعة Flutter.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/permissions/permissions.dart';
import '../../../../../../../core/service_locator/init/init.dart';
import '../../../../../../../core/session/session_manager.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../auth/presentation/shared/impersonation_scope.dart';
import '../../../../../../clients/presentation/shared/client_avatar.dart';
import '../../../../../../clients/presentation/shared/client_contact_actions.dart';
import '../../../../../models/representative_model.dart';
import '../../../../shared/commission_payout_sheet.dart';
import '../../../../shared/logic/sub_treasuries_bloc.dart';
import '../../../../shared/representative_badges.dart';

/// الهيدر: الاسم والحالة والتقييم والصلاحيات والتواصل، وزرارين "صرف عمولة"
/// و"دخول بحسابه" حسب الصلاحية.
class RepresentativeDetailsHeader extends StatelessWidget {
  const RepresentativeDetailsHeader({super.key, required this.representative});

  final Representative representative;

  /// الدخول بحساب المندوب: `UserManagement`، وعنده حساب دخول، والمستخدم
  /// مش داخل بحساب مندوب بالفعل.
  static bool canImpersonate(Representative rep) =>
      getIt<PermissionsService>().canManageAppUsers &&
      rep.canImpersonate &&
      !(getIt<SessionManager>().current?.isImpersonation ?? false);

  @override
  Widget build(BuildContext context) {
    final rep = representative;
    final horizontal = context.contentHorizontalPadding(16.w);

    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(horizontal, 8.h, horizontal, 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ClientAvatar(name: rep.fullName, size: 60),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rep.fullName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextTheme.h3,
                    ),
                    SizedBox(height: 4.h),
                    RatingStars(rating: rep.performanceRating, size: 16),
                  ],
                ),
              ),
              ClientContactActions(
                phoneNumber: rep.phoneNumber,
                onUnavailable: () =>
                    AppSnack.error(context, 'common.app_not_installed'.tr()),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Wrap(
            spacing: 6.w,
            runSpacing: 6.h,
            children: [
              RepresentativeStatusChip(status: rep.status),
              CommissionRateChip(percent: rep.profitRatePercent),
              RepresentativePermissionChip(permission: rep.permissions),
            ],
          ),
          SizedBox(height: 8.h),
          _InfoLine(icon: Icons.phone_outlined, text: AppFormat.phone(rep.phoneNumber)),
          if (rep.email.isNotEmpty)
            _InfoLine(icon: Icons.email_outlined, text: rep.email),
          _Actions(representative: rep),
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 4.h),
      child: Row(
        children: [
          Icon(icon, size: 14.sp, color: AppColors.textHint),
          SizedBox(width: 6.w),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textDirection: TextDirection.ltr,
              style: AppTextTheme.caption,
            ),
          ),
        ],
      ),
    );
  }
}

/// "صرف عمولة" (بس لو فيه مستحق والمستخدم معاه `Treasury.FullAccess`)
/// و"دخول بحسابه".
class _Actions extends StatelessWidget {
  const _Actions({required this.representative});

  final Representative representative;

  @override
  Widget build(BuildContext context) {
    final rep = representative;
    final treasury = context.select<SubTreasuriesBloc, RepresentativeTreasury?>(
      (bloc) => bloc.of(rep.id),
    );
    final canPay = getIt<PermissionsService>().canPayCommission &&
        (treasury?.hasOutstanding ?? false);
    final canImpersonate = RepresentativeDetailsHeader.canImpersonate(rep);

    if (!canPay && !canImpersonate) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.only(top: 12.h),
      child: Row(
        spacing: 8.w,
        children: [
          if (canPay)
            Expanded(
              child: FilledButton.icon(
                onPressed: () => CommissionPayoutSheet.show(
                  context,
                  representativeId: rep.id,
                  representativeName: rep.fullName,
                  outstanding: treasury!.outstandingCommission,
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.mainAppColor,
                  minimumSize: Size(0, 44.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
                icon: Icon(Icons.payments_outlined, size: 18.sp),
                label: Text(
                  'representatives.pay_commission'.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.buttonSmall,
                ),
              ),
            ),
          if (canImpersonate)
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => ImpersonationScope.start(
                  context,
                  userId: rep.appUser!.id,
                  name: rep.fullName,
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.warning,
                  side: const BorderSide(color: AppColors.warning),
                  minimumSize: Size(0, 44.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
                icon: Icon(Icons.login_rounded, size: 18.sp),
                label: Text(
                  'auth.impersonate'.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextTheme.body2.copyWith(
                    color: AppColors.warning,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
