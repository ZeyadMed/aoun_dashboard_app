import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../../core/extensions/extensions.dart';
import '../../../../../../../core/helpers/helpers.dart';
import '../../../../../../../core/theme/app_colors.dart';
import '../../../../../../../core/theme/app_text_theme.dart';
import '../../data/client_details_model_request.dart';
import '../logic/client_contracts_bloc.dart';

/// كروت الإحصائيات: العدّادات من تفاصيل العميل، والمبالغ من ملخص العقود.
class ClientDetailsStats extends StatelessWidget {
  const ClientDetailsStats({super.key, required this.details});

  final ClientDetailsResponse details;

  @override
  Widget build(BuildContext context) {
    final horizontal = context.contentHorizontalPadding(16.w);

    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(horizontal, 16.h, horizontal, 8.h),
      child: BlocSelector<ClientContractsBloc, ClientContractsState,
          ContractsSummary?>(
        selector: (state) => state.data?.summary,
        builder: (context, summary) {
          final cards = [
            _StatData(
              label: 'clients.total_contracts'.tr(),
              value: AppFormat.integer(details.totalContractsCount),
              icon: Icons.description_outlined,
              color: AppColors.mainAppColor,
            ),
            _StatData(
              label: 'clients.overdue_contracts'.tr(),
              value: AppFormat.integer(details.overdueContractsCount),
              icon: Icons.warning_amber_rounded,
              color: details.overdueContractsCount > 0
                  ? AppColors.error
                  : AppColors.textSecondary,
            ),
            _StatData(
              label: 'clients.contracts_value'.tr(),
              value: _money(summary?.totalContractsValue),
              icon: Icons.account_balance_wallet_outlined,
              color: AppColors.info,
            ),
            _StatData(
              label: 'clients.total_remaining'.tr(),
              value: _money(summary?.totalRemaining),
              icon: Icons.hourglass_bottom,
              color: AppColors.warning,
            ),
            _StatData(
              label: 'clients.total_overdue'.tr(),
              value: _money(summary?.totalOverdue),
              icon: Icons.error_outline,
              color: (summary?.totalOverdue ?? 0) > 0
                  ? AppColors.error
                  : AppColors.textSecondary,
            ),
          ];

          // الأعمدة بتتغيّر حسب المقاس؛ الارتفاع بيتحدد من المحتوى
          // (Wrap مش Grid بنسبة ثابتة) عشان النص ميتقصّش.
          final columns = context.responsiveValue(
            smallMobile: 2,
            mobile: 3,
            tablet: 3,
          );
          final spacing = 8.w;

          return LayoutBuilder(
            builder: (context, constraints) {
              final width =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final card in cards)
                    SizedBox(width: width, child: _StatCard(data: card)),
                ],
              );
            },
          );
        },
      ),
    );
  }

  /// "-" لحد ما ملخص العقود يوصل.
  static String _money(num? value) =>
      value == null ? '-' : AppFormat.money(value);
}

class _StatData {
  const _StatData({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.data});

  final _StatData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.bgSecondary,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(data.icon, size: 18.sp, color: data.color),
          SizedBox(height: 6.h),
          // المبالغ الكبيرة بتصغر بدل ما تتقص أو تعمل overflow.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              data.value,
              maxLines: 1,
              style: AppTextTheme.body1Bold.copyWith(color: data.color),
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            data.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextTheme.caption.copyWith(fontSize: 11.sp),
          ),
        ],
      ),
    );
  }
}
