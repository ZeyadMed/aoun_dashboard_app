// `easy_localization` بتصدّر `TextDirection` بتاعة intl، وإحنا عايزين
// بتاعة Flutter.
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../../../../../../core/widgets/widgets.dart';
import '../../../../../../clients/presentation/shared/client_avatar.dart';
import '../../../../../../clients/presentation/shared/client_contact_actions.dart';
import '../../../../../models/representative_model.dart';
import '../../../../shared/logic/sub_treasuries_bloc.dart';
import '../../../../shared/representative_badges.dart';

/// كارت المندوب: أول حرف من الاسم، والاسم والموبايل وزرار اتصال، والحالة
/// ونسبة العمولة والتقييم، والرصيد والمستحق.
class RepresentativeCard extends StatelessWidget {
  const RepresentativeCard({
    super.key,
    required this.representative,
    required this.onTap,
  });

  final Representative representative;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final rep = representative;

    return Opacity(
      opacity: rep.status == RepresentativeStatus.inactive ? 0.65 : 1,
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Header(representative: rep),
                SizedBox(height: 10.h),
                Wrap(
                  spacing: 6.w,
                  runSpacing: 6.h,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    RepresentativeStatusChip(status: rep.status),
                    CommissionRateChip(percent: rep.profitRatePercent),
                    RatingStars(rating: rep.performanceRating),
                  ],
                ),
                SizedBox(height: 10.h),
                _Amounts(representativeId: rep.id),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.representative});

  final Representative representative;

  @override
  Widget build(BuildContext context) {
    final rep = representative;
    return Row(
      children: [
        ClientAvatar(name: rep.fullName, size: 46),
        SizedBox(width: 10.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                rep.fullName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextTheme.h4,
              ),
              SizedBox(height: 2.h),
              Text(
                AppFormat.phone(rep.phoneNumber),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textDirection: TextDirection.ltr,
                style: AppTextTheme.caption,
              ),
            ],
          ),
        ),
        if (rep.phoneNumber.isNotEmpty)
          ContactActionButton(
            icon: Icons.phone,
            color: AppColors.info,
            background: AppColors.infoLight,
            tooltip: 'common.call'.tr(),
            onTap: () async {
              final ok = await AppLauncher.call(rep.phoneNumber);
              if (!ok && context.mounted) {
                AppSnack.error(context, 'common.app_not_installed'.tr());
              }
            },
          ),
      ],
    );
  }
}

/// الرصيد الحقيقي والمستحق من `sub-treasuries`. "-" لحد ما توصل.
class _Amounts extends StatelessWidget {
  const _Amounts({required this.representativeId});

  final int representativeId;

  @override
  Widget build(BuildContext context) {
    final treasury = context.select<SubTreasuriesBloc, RepresentativeTreasury?>(
      (bloc) => bloc.of(representativeId),
    );

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.bgPrimary,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: _Amount(
              label: 'representatives.balance'.tr(),
              value: treasury?.balance,
              color: signedColor(treasury?.balance ?? 0),
            ),
          ),
          Expanded(
            child: _Amount(
              label: 'representatives.commission_outstanding'.tr(),
              value: treasury?.outstandingCommission,
              color: AppColors.mainAppColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _Amount extends StatelessWidget {
  const _Amount({required this.label, required this.value, required this.color});

  final String label;
  final num? value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextTheme.caption.copyWith(fontSize: 11.sp)),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            AppFormat.money(value),
            maxLines: 1,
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
